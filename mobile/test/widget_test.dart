import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parent_bridge/main.dart';
import 'package:parent_bridge/models/parent_bridge_models.dart';
import 'package:parent_bridge/navigation/app_router.dart';
import 'package:parent_bridge/services/supabase_repository.dart';
import 'package:parent_bridge/state/app_state.dart';
import 'package:parent_bridge/utils/password_validator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeSupabaseRepository extends SupabaseRepository {
  bool _signedIn = false;

  @override
  Session? get currentSession => _signedIn
      ? Session(
          accessToken: 'fake-token',
          tokenType: 'bearer',
          user: const User(
            id: 'p1',
            appMetadata: {},
            userMetadata: {},
            aud: 'authenticated',
            createdAt: '2026-01-01T00:00:00Z',
          ),
        )
      : null;

  @override
  Future<ParentProfile> signIn({
    required String email,
    required String password,
  }) async {
    _signedIn = true;
    return const ParentProfile(
      id: 'p1',
      fullName: 'Nadia Raza',
      email: 'nadia@mail.com',
      role: 'parent',
      isActive: true,
    );
  }

  @override
  Future<void> signOut() async {
    _signedIn = false;
  }

  @override
  Future<List<ChildProfile>> fetchLinkedChildren() async => const [
        ChildProfile(
          id: 'c1',
          name: 'Ali Khan',
          classId: 'cls1',
          className: 'Class 8-A',
          rollNumber: '01',
          attendancePercent: 92,
          lastResultPercent: 78,
          todayStatus: AttendanceStatus.present,
          presentCount: 21,
          absentCount: 2,
          lateCount: 1,
          recentDays: [
            AttendanceDayRecord(dateLabel: 'Today', status: AttendanceStatus.present),
          ],
          exams: [],
        ),
      ];

  @override
  Future<List<Announcement>> fetchAnnouncements() async => const [];
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('ParentBridge signs in via repository and navigates to Home',
      (WidgetTester tester) async {
    final appState = AppState(repository: _FakeSupabaseRepository());

    await tester.pumpWidget(
      ParentBridgeApp(
        appState: appState,
        initialRoute: AppRoutes.login,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ParentBridge'), findsOneWidget);
    expect(find.text('Parent App'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).last, 'Password@1');
    await tester.tap(find.text('Sign in to ParentBridge'));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsWidgets);
    expect(find.text('Ali Khan'), findsOneWidget);
    expect(find.text('Class 8-A · Roll 01'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    appState.dispose();
  });

  testWidgets('LoadingScreen renders brand mark and navigates to Login when signed out',
      (WidgetTester tester) async {
    final appState = AppState(repository: _FakeSupabaseRepository());

    await tester.pumpWidget(
      ParentBridgeApp(
        appState: appState,
        initialRoute: AppRoutes.loading,
      ),
    );
    await tester.pump();

    expect(find.text('ParentBridge'), findsOneWidget);
    expect(find.text('Connecting parents, teachers & schools'), findsOneWidget);
    expect(find.text('Syncing student updates'), findsOneWidget);
    expect(find.text('Continue to Portal'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    appState.dispose();
  });

  testWidgets('ParentBridge toggles dark mode from app bar and settings',
      (WidgetTester tester) async {
    final appState = AppState(repository: _FakeSupabaseRepository());

    await tester.pumpWidget(
      ParentBridgeApp(
        appState: appState,
        initialRoute: AppRoutes.login,
      ),
    );
    await tester.pumpAndSettle();

    expect(appState.isDarkMode, isFalse);
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);

    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();

    expect(appState.isDarkMode, isTrue);
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
  });

  test('validatePassword enforces length, upper, lower, number, and special char', () {
    expect(validatePassword('Ab1!').valid, isFalse); // too short (< 6)
    expect(validatePassword('Abcdefgh1234567!').valid, isFalse); // too long (> 15)
    expect(validatePassword('abcdef1!').valid, isFalse); // no uppercase
    expect(validatePassword('ABCDEF1!').valid, isFalse); // no lowercase
    expect(validatePassword('Abcdefg!').valid, isFalse); // no number
    expect(validatePassword('Abcdef12').valid, isFalse); // no special char
    expect(validatePassword('Parent@123').valid, isTrue);
  });

  testWidgets('Password field toggles visibility and validates input',
      (WidgetTester tester) async {
    final appState = AppState(repository: _FakeSupabaseRepository());

    await tester.pumpWidget(
      ParentBridgeApp(
        appState: appState,
        initialRoute: AppRoutes.login,
      ),
    );
    await tester.pumpAndSettle();

    // Initially obscured with show-password icon
    final passwordFieldFinder = find.byType(TextField).last;
    expect(tester.widget<TextField>(passwordFieldFinder).obscureText, isTrue);
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

    // Toggle show password
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(passwordFieldFinder).obscureText, isFalse);
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    // Enter weak password and tap Login -> stays on LoginScreen with checklist
    await tester.enterText(find.byType(TextFormField).last, 'weak');
    await tester.tap(find.text('Sign in to ParentBridge'));
    await tester.pumpAndSettle();

    expect(find.text('Parent App'), findsOneWidget);
    expect(find.text('6–15 characters'), findsOneWidget);
    expect(find.text('At least 1 uppercase letter (A-Z)'), findsOneWidget);
  });

  testWidgets('Session times out after inactivity and returns to LoginScreen',
      (WidgetTester tester) async {
    final appState = AppState(
      repository: _FakeSupabaseRepository(),
      sessionTimeout: const Duration(seconds: 5),
    );

    await tester.pumpWidget(
      ParentBridgeApp(
        appState: appState,
        initialRoute: AppRoutes.login,
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).last, 'Password@1');
    await tester.tap(find.text('Sign in to ParentBridge'));
    await tester.pumpAndSettle();

    expect(appState.hasSession, isTrue);
    expect(find.text('Ali Khan'), findsOneWidget);

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    expect(appState.hasSession, isFalse);
    expect(appState.sessionExpired, isTrue);
    expect(find.text('Parent App'), findsOneWidget);
    expect(
      find.text('Session timed out after 30 minutes of inactivity. Please sign in again.'),
      findsOneWidget,
    );
    appState.dispose();
  });
}
