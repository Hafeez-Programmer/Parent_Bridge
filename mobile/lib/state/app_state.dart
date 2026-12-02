import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/parent_bridge_models.dart';
import '../services/supabase_repository.dart';

class AppState extends ChangeNotifier {
  AppState({
    SupabaseRepository? repository,
    this.sessionTimeout = const Duration(minutes: 30),
  }) : _repo = repository ?? SupabaseRepository();

  static const String _lastActivityKey = 'pb_last_activity_ms';

  final SupabaseRepository _repo;
  final Duration sessionTimeout;

  Timer? _inactivityTimer;
  DateTime? _lastActivityAt;
  DateTime? _lastPersistedAt;
  bool _sessionExpired = false;

  ParentProfile? _profile;
  List<ChildProfile> _children = [];
  List<Announcement> _announcements = [];
  final Set<String> _readAnnouncementIds = {};
  int _selectedChildIndex = 0;

  bool _isLoading = false;
  String? _errorMessage;

  bool _announcementAlerts = true;
  bool _absenceAlerts = true;
  bool _resultAlerts = true;
  bool _isDarkMode = false;

  ParentProfile? get profile => _profile;
  List<ChildProfile> get children => List.unmodifiable(_children);
  int get selectedChildIndex => _selectedChildIndex;
  ChildProfile? get activeChild =>
      _children.isEmpty ? null : _children[_selectedChildIndex.clamp(0, _children.length - 1)];
  List<Announcement> get announcements => List.unmodifiable(_announcements);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasSession => _repo.currentSession != null;

  bool get announcementAlerts => _announcementAlerts;
  bool get absenceAlerts => _absenceAlerts;
  bool get resultAlerts => _resultAlerts;
  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  bool get sessionExpired => _sessionExpired;

  void clearSessionExpired() {
    if (!_sessionExpired) return;
    _sessionExpired = false;
    notifyListeners();
  }

  Future<void> initialize() async {
    if (_repo.currentSession == null) return;

    final expired = await _isPersistedSessionExpired();
    if (expired) {
      await signOut(expired: true);
      return;
    }

    _markActive(persist: true);
    await refreshDashboard();
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _sessionExpired = false;
    notifyListeners();

    try {
      _profile = await _repo.signIn(email: email, password: password);
      _markActive(persist: true);
      await _loadDashboardData();
      _isLoading = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Sign in failed: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> refreshDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile ??= await _repo.fetchParentProfile();
      await _loadDashboardData();
    } catch (e) {
      _errorMessage = 'Failed to load data: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadDashboardData() async {
    final loadedChildren = await _repo.fetchLinkedChildren();
    final loadedAnnouncements = await _repo.fetchAnnouncements();

    _children = loadedChildren;
    if (_selectedChildIndex >= _children.length) {
      _selectedChildIndex = 0;
    }
    _announcements = loadedAnnouncements
        .map((a) => a.copyWith(unread: !_readAnnouncementIds.contains(a.id)))
        .toList();
  }

  Future<bool> linkChild({
    required String linkCode,
    required String rollNumber,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final linkedStudentId = await _repo.linkChild(
        linkCode: linkCode,
        rollNumber: rollNumber,
      );
      await _loadDashboardData();
      final idx = _children.indexWhere((c) => c.id == linkedStudentId);
      if (idx != -1) {
        _selectedChildIndex = idx;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } on PostgrestException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Could not link child: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> sendPasswordReset(String email) => _repo.sendPasswordReset(email);

  Future<void> signOut({bool expired = false}) async {
    _inactivityTimer?.cancel();
    _inactivityTimer = null;
    _lastActivityAt = null;
    _lastPersistedAt = null;
    await _clearPersistedActivity();
    await _repo.signOut();
    _profile = null;
    _children = [];
    _announcements = [];
    _selectedChildIndex = 0;
    _errorMessage = null;
    _sessionExpired = expired;
    notifyListeners();
  }

  /// Records user interaction and resets the 30-minute inactivity timer.
  void recordActivity() {
    if (!hasSession) return;
    final now = DateTime.now();
    if (_lastActivityAt != null && now.difference(_lastActivityAt!) >= sessionTimeout) {
      unawaited(signOut(expired: true));
      return;
    }
    _markActive(
      persist: _lastPersistedAt == null ||
          now.difference(_lastPersistedAt!) >= const Duration(seconds: 10),
    );
  }

  /// Checks whether the active session has exceeded [sessionTimeout] (e.g. on app resume).
  Future<void> checkSessionTimeout() async {
    if (!hasSession) return;
    final now = DateTime.now();
    if (_lastActivityAt != null && now.difference(_lastActivityAt!) >= sessionTimeout) {
      await signOut(expired: true);
      return;
    }
    if (await _isPersistedSessionExpired()) {
      await signOut(expired: true);
      return;
    }
    _markActive(persist: false);
  }

  void _markActive({required bool persist}) {
    final now = DateTime.now();
    _lastActivityAt = now;
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(sessionTimeout, () {
      if (hasSession) {
        unawaited(signOut(expired: true));
      }
    });
    if (persist) {
      _lastPersistedAt = now;
      unawaited(_persistActivity(now));
    }
  }

  Future<bool> _isPersistedSessionExpired() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastMs = prefs.getInt(_lastActivityKey);
      if (lastMs == null) return false;
      final last = DateTime.fromMillisecondsSinceEpoch(lastMs);
      return DateTime.now().difference(last) >= sessionTimeout;
    } catch (_) {
      return false;
    }
  }

  Future<void> _persistActivity(DateTime at) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_lastActivityKey, at.millisecondsSinceEpoch);
    } catch (_) {
      // Ignore storage errors in headless/test environments.
    }
  }

  Future<void> _clearPersistedActivity() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_lastActivityKey);
    } catch (_) {
      // Ignore storage errors in headless/test environments.
    }
  }

  @override
  void dispose() {
    _inactivityTimer?.cancel();
    super.dispose();
  }

  void selectChild(int index) {
    if (index < 0 || index >= _children.length) return;
    _selectedChildIndex = index;
    notifyListeners();
  }

  void markAnnouncementRead(String id) {
    _readAnnouncementIds.add(id);
    final idx = _announcements.indexWhere((a) => a.id == id);
    if (idx == -1 || !_announcements[idx].unread) return;
    _announcements[idx] = _announcements[idx].copyWith(unread: false);
    notifyListeners();
  }

  void setAnnouncementAlerts(bool value) {
    _announcementAlerts = value;
    notifyListeners();
  }

  void setAbsenceAlerts(bool value) {
    _absenceAlerts = value;
    notifyListeners();
  }

  void setResultAlerts(bool value) {
    _resultAlerts = value;
    notifyListeners();
  }

  void setDarkMode(bool value) {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }
}
