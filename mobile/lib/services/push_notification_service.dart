import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (e) {
    debugPrint('FCM background init failed: $e');
  }
}

class PushNotificationService {
  PushNotificationService();

  static const String _channelId = 'parent_bridge_updates';
  static const String _channelName = 'ParentBridge Updates';
  static const String _channelDescription =
      'Notifications for school announcements, marks, and exam results.';

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  String? _latestToken;
  Completer<String?>? _tokenCompleter;
  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onMessageOpenedSub;

  Future<void> Function(String? token)? onTokenChanged;
  Future<void> Function()? onForegroundNotification;
  void Function(String? type)? onNotificationOpened;
  bool Function()? isNotificationsEnabled;

  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }

      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings();
      const initSettings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
      );

      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (details) {
          onNotificationOpened?.call(details.payload);
        },
      );

      const androidChannel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDescription,
        importance: Importance.high,
      );

      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(androidChannel);

      _tokenRefreshSub = messaging.onRegistered.listen((token) {
        _latestToken = token;
        if (_tokenCompleter != null && !_tokenCompleter!.isCompleted) {
          _tokenCompleter!.complete(token);
        }
        onTokenChanged?.call(token);
      });

      _onMessageSub = FirebaseMessaging.onMessage.listen((message) {
        _handleForegroundMessage(message);
      });

      _onMessageOpenedSub =
          FirebaseMessaging.onMessageOpenedApp.listen((message) {
        final type = message.data['type'] as String?;
        onNotificationOpened?.call(type);
      });

      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        final type = initialMessage.data['type'] as String?;
        onNotificationOpened?.call(type);
      }

      _initialized = true;

      // Pre-warm FCM token so it is ready immediately on sign-in.
      try {
        // ignore: deprecated_member_use
        final token = await messaging.getToken();
        if (token != null && token.isNotEmpty) {
          _latestToken = token;
          debugPrint('FCM init token ready (${token.length} chars)');
          onTokenChanged?.call(token);
        } else {
          debugPrint('FCM init token was null/empty');
        }
      } catch (e) {
        debugPrint('FCM init getToken error: $e');
      }
    } catch (e) {
      debugPrint('PushNotificationService initialize error: $e');
    }
  }

  Future<String?> getToken() async {
    if (kIsWeb) return null;
    try {
      if (!_initialized) {
        await initialize();
      }
      if (Firebase.apps.isEmpty) return null;
      if (_latestToken != null && _latestToken!.isNotEmpty) {
        return _latestToken;
      }
      // ignore: deprecated_member_use
      final directToken = await FirebaseMessaging.instance.getToken();
      if (directToken != null && directToken.isNotEmpty) {
        _latestToken = directToken;
        return directToken;
      }
      _tokenCompleter ??= Completer<String?>();
      await FirebaseMessaging.instance.register();
      return await _tokenCompleter!.future.timeout(
        const Duration(seconds: 5),
        onTimeout: () => _latestToken,
      );
    } catch (e) {
      debugPrint('Failed to fetch FCM token: $e');
      return null;
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    await onForegroundNotification?.call();

    final enabled = isNotificationsEnabled?.call() ?? true;
    if (!enabled) return;

    final notification = message.notification;
    final title = notification?.title ??
        (message.data['title'] as String?) ??
        'ParentBridge Update';
    final body = notification?.body ?? (message.data['body'] as String?) ?? '';
    final type = message.data['type'] as String?;

    try {
      await _localNotifications.show(
        message.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        payload: type,
      );
    } catch (e) {
      debugPrint('Failed to display local notification: $e');
    }
  }

  Future<void> dispose() async {
    await _tokenRefreshSub?.cancel();
    await _onMessageSub?.cancel();
    await _onMessageOpenedSub?.cancel();
  }
}
