import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'navigation/app_router.dart';
import 'services/push_notification_service.dart';
import 'state/app_state.dart';
import 'state/app_state_scope.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  final pushService = PushNotificationService();
  await pushService.initialize();

  final appState = AppState(pushService: pushService);
  pushService.isNotificationsEnabled = () => appState.notificationsEnabled;
  pushService.onTokenChanged = (token) => appState.syncPushToken(token);
  pushService.onForegroundNotification = () async {
    if (appState.hasSession) {
      await appState.refreshDashboard();
    }
  };

  runApp(ParentBridgeApp(appState: appState, pushService: pushService));
}

class ParentBridgeApp extends StatefulWidget {
  const ParentBridgeApp({
    super.key,
    this.appState,
    this.pushService,
    this.initialRoute,
  });

  final AppState? appState;
  final PushNotificationService? pushService;
  final String? initialRoute;

  @override
  State<ParentBridgeApp> createState() => _ParentBridgeAppState();
}

class _ParentBridgeAppState extends State<ParentBridgeApp> with WidgetsBindingObserver {
  late final AppState _appState;
  late final bool _ownsState;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  bool _redirectingToLogin = false;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.appState == null;
    _appState = widget.appState ?? AppState();
    WidgetsBinding.instance.addObserver(this);
    _appState.addListener(_handleAppStateChange);
    widget.pushService?.onNotificationOpened = _handleNotificationOpened;
  }

  void _handleNotificationOpened(String? type) {
    if (!_appState.hasSession) return;
    final tabIndex = switch (type) {
      'announcement' => 3,
      'marks' || 'result' => 2,
      _ => 0,
    };
    _navigatorKey.currentState?.pushNamedAndRemoveUntil(
      AppRoutes.main,
      (route) => false,
      arguments: tabIndex,
    );
  }

  void _handleAppStateChange() {
    if (_appState.sessionExpired && !_redirectingToLogin) {
      _redirectingToLogin = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _redirectingToLogin = false;
        _navigatorKey.currentState?.pushNamedAndRemoveUntil(
          AppRoutes.login,
          (route) => false,
        );
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _appState.checkSessionTimeout();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _appState.removeListener(_handleAppStateChange);
    if (_ownsState) {
      _appState.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final route = widget.initialRoute ?? AppRoutes.loading;

    return AppStateScope(
      state: _appState,
      child: ListenableBuilder(
        listenable: _appState,
        builder: (context, _) {
          return Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (_) => _appState.recordActivity(),
            child: MaterialApp(
              navigatorKey: _navigatorKey,
              title: 'ParentBridge',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: _appState.themeMode,
              initialRoute: route,
              onGenerateInitialRoutes: (initialRoute) => [
                AppRouter.onGenerateRoute(RouteSettings(name: initialRoute)),
              ],
              onGenerateRoute: AppRouter.onGenerateRoute,
            ),
          );
        },
      ),
    );
  }
}
