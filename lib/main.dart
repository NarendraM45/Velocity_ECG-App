import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'shared/theme/app_theme.dart';
import 'features/monitor/monitor_screen.dart';
import 'features/history/history_screen.dart';
import 'features/reports/reports_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/alerts/threshold_settings_screen.dart';
import 'features/alerts/emergency_contact_screen.dart';
import 'features/alerts/emergency_overlay.dart';
import 'features/alerts/emergency_sos_controller.dart';
import 'features/alerts/alert_service.dart';
import 'widgets/connectivity_status_bar.dart';

// Auth screens
import 'features/auth/login_screen.dart';
import 'features/auth/otp_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/onboarding/onboarding_screen.dart';

import 'features/anomaly/services/anomaly_capture_service.dart';
import 'features/alerts/alert_threshold_model.dart';
import 'features/anomaly/models/anomaly_clip.dart';
import 'features/breathing/models/breathing_session.dart';
import 'core/services/storage_service.dart';
import 'core/models/ecg_session.dart';
import 'core/models/user.dart';
import 'core/models/ecg_annotation.dart';
import 'features/alerts/models/emergency_contact.dart';
import 'core/providers/settings_provider.dart';
import 'core/providers/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait for medical-grade display consistency
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Transparent status bar for immersive feel
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.black,
  ));

  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize Local Notifications
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  final dir = await getApplicationDocumentsDirectory();
  final isar = await Isar.open(
    [
      EcgSessionSchema,
      UserSchema,
      AlertThresholdModelSchema,
      AnomalyClipSchema,
      BreathingSessionSchema,
      EcgAnnotationSchema,
      EmergencyContactSchema,
    ],
    directory: dir.path,
  );

  runApp(ProviderScope(
    overrides: [isarProvider.overrideWithValue(isar)],
    child: const EcgSuasApp(),
  ));
}

// ── Custom page transition for silky navigation ──────────────────────────────
CustomTransitionPage<void> _buildFadeSlideTransition({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 400),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.03), end: Offset.zero).animate(curved),
          child: child,
        ),
      );
    },
  );
}

// ── Router Notifier for Auth ─────────────────────────────────────────────────
class RouterNotifier extends ChangeNotifier {
  final Ref _ref;
  RouterNotifier(this._ref) {
    _ref.listen<AuthState>(
      authProvider,
      (_, __) => notifyListeners(),
    );
  }
}

// ── Router Provider ──────────────────────────────────────────────────────────
final routerProvider = Provider<GoRouter>((ref) {
  final notifier = RouterNotifier(ref);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: notifier,
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      
      final isAuth = authState.status == AuthStatus.authenticated;
      final isUnknown = authState.status == AuthStatus.unknown;
      final onboardingComplete =
          SharedPreferences.getInstance().then((p) => p.getBool('onboarding_complete') ?? false);
      
      final loc = state.uri.toString();
      final inSplash = loc == '/splash';
      final inOnboarding = loc == '/onboarding';
      final inLogin = loc == '/login';
      final inOtp = loc.startsWith('/otp');
      final inRegister = loc.startsWith('/register');
      final inAuthFlow = inLogin || inOtp || inRegister;

      // Until status is known, let it sit on splash
      if (isUnknown) return inSplash ? null : '/splash';

      return onboardingComplete.then((isOnboarded) {
        if (!isOnboarded) {
          if (inSplash || inOnboarding) return null;
          return '/onboarding';
        }

        if (inOnboarding) {
          return isAuth ? '/monitor' : '/login';
        }

        if (inSplash && !isUnknown) {
          if (isAuth) return '/monitor';
          return '/login';
        }

        if (!isAuth && !inAuthFlow) return '/login';
        if (isAuth && inAuthFlow) return '/monitor';

        return null;
      });
    },
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (_, state) => _buildFadeSlideTransition(
          key: state.pageKey,
          child: const _SplashScreen(),
        ),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (_, state) => _buildFadeSlideTransition(
          key: state.pageKey,
          child: const OnboardingScreen(),
        ),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (_, state) => _buildFadeSlideTransition(
          key: state.pageKey,
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: '/otp',
        pageBuilder: (_, state) => _buildFadeSlideTransition(
          key: state.pageKey,
          child: OtpScreen(phone: state.extra as String),
        ),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (_, state) => _buildFadeSlideTransition(
          key: state.pageKey,
          child: RegisterScreen(phone: state.extra as String),
        ),
      ),
      // Main app shell with animated transitions
      ShellRoute(
        builder: (context, state, child) => _ScaffoldWithBottomNavBar(child: child),
        routes: [
          GoRoute(
            path: '/monitor',
            pageBuilder: (_, state) => _buildFadeSlideTransition(
              key: state.pageKey,
              child: const MonitorScreen(),
            ),
          ),
          GoRoute(
            path: '/history',
            pageBuilder: (_, state) => _buildFadeSlideTransition(
              key: state.pageKey,
              child: const HistoryScreen(),
            ),
          ),
          GoRoute(
            path: '/reports',
            pageBuilder: (_, state) => _buildFadeSlideTransition(
              key: state.pageKey,
              child: const ReportsScreen(),
            ),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (_, state) => _buildFadeSlideTransition(
              key: state.pageKey,
              child: const SettingsScreen(),
            ),
          ),
          GoRoute(
            path: '/settings/thresholds',
            pageBuilder: (_, state) => _buildFadeSlideTransition(
              key: state.pageKey,
              child: const ThresholdSettingsScreen(),
            ),
          ),
          GoRoute(
            path: '/settings/emergency-contacts',
            pageBuilder: (_, state) => _buildFadeSlideTransition(
              key: state.pageKey,
              child: const EmergencyContactScreen(),
            ),
          ),
        ],
      ),
    ],
  );
});

// ── Root App ──────────────────────────────────────────────────────────────────
class EcgSuasApp extends ConsumerWidget {
  const EcgSuasApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(routerProvider);

    // Initialize core background services
    ref.watch(anomalyCaptureServiceProvider);
    ref.watch(alertServiceProvider);

    return MaterialApp.router(
      title: 'ECG-SUAS',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}

// ── Beautiful Animated Splash Screen ─────────────────────────────────────────
class _SplashScreen extends StatefulWidget {
  const _SplashScreen();

  @override
  State<_SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<_SplashScreen> {
  @override
  void initState() {
    super.initState();
    // After splash, router redirect takes over based on auth state
    Future.delayed(const Duration(milliseconds: 2800), () {
      if (mounted) {
        // Just trigger a rebuild on the outermost router scope; 
        // GoRouter redirect logic handles /login vs /monitor.
        // We use context.go to ensure redirect triggers if we are stuck on /splash
        context.go('/monitor'); 
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF080C18),
              Color(0xFF0A1628),
              Color(0xFF061230),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Hero(
                tag: 'app_logo',
                child: Container(
                  width: 120, height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [AppTheme.primary, AppTheme.secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withValues(alpha: 0.5),
                        blurRadius: 40,
                        spreadRadius: 8,
                      ),
                      BoxShadow(
                        color: AppTheme.secondary.withValues(alpha: 0.3),
                        blurRadius: 60,
                        spreadRadius: 12,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.monitor_heart_rounded, color: Colors.white, size: 60),
                ),
              )
                  .animate()
                  .scale(
                    begin: const Offset(0.5, 0.5),
                    end: const Offset(1.0, 1.0),
                    duration: 600.ms,
                    curve: Curves.elasticOut,
                  )
                  .then()
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .scale(
                    begin: const Offset(1.0, 1.0),
                    end: const Offset(1.05, 1.05),
                    duration: 1200.ms,
                    curve: Curves.easeInOut,
                  ),

              const SizedBox(height: 40),

              Text(
                'ECG-SUAS',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 6,
                  color: AppTheme.primary,
                ),
              ).animate().fadeIn(delay: 300.ms, duration: 600.ms).slideY(begin: 0.4),

              const SizedBox(height: 8),

              Text(
                'Secure ECG Telemetry System',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                  letterSpacing: 2,
                ),
              ).animate().fadeIn(delay: 500.ms, duration: 600.ms),

              const SizedBox(height: 48),

              SizedBox(
                width: 200,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    minHeight: 3,
                    color: AppTheme.primary,
                    backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                  ),
                ),
              ).animate().fadeIn(delay: 700.ms, duration: 400.ms).shimmer(
                delay: 800.ms,
                duration: 1500.ms,
                color: AppTheme.primary.withValues(alpha: 0.3),
              ),

              const SizedBox(height: 16),

              Text(
                'Initializing Secure Channel…',
                style: TextStyle(
                  color: AppTheme.textSecondary.withValues(alpha: 0.6),
                  fontSize: 12,
                  letterSpacing: 1.5,
                ),
              ).animate().fadeIn(delay: 900.ms, duration: 400.ms),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Shell Bottom Nav with Animated Transitions ──────────────────────────────
class _ScaffoldWithBottomNavBar extends ConsumerStatefulWidget {
  const _ScaffoldWithBottomNavBar({required this.child});
  final Widget child;

  @override
  ConsumerState<_ScaffoldWithBottomNavBar> createState() => _ScaffoldWithBottomNavBarState();
}

class _ScaffoldWithBottomNavBarState extends ConsumerState<_ScaffoldWithBottomNavBar> {
  OverlayEntry? _sosEntry;

  @override
  void initState() {
    super.initState();
    ref.listenManual<EmergencySosEvent?>(
      emergencySosControllerProvider,
      (previous, next) {
        if (next == null) {
          _removeSosOverlay();
        } else {
          _showSosOverlay(next);
        }
      },
      fireImmediately: true,
    );
  }

  int _selectedIndex(BuildContext context) {
    final loc = GoRouterState.of(context).uri.toString();
    if (loc.startsWith('/monitor')) return 0;
    if (loc.startsWith('/history')) return 1;
    if (loc.startsWith('/reports')) return 2;
    if (loc.startsWith('/settings')) return 3;
    return 0;
  }

  void _onTap(int index, BuildContext context) {
    const routes = ['/monitor', '/history', '/reports', '/settings'];
    context.go(routes[index]);
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _selectedIndex(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Column(
        children: [
          const SafeArea(bottom: false, child: ConnectivityStatusBar()),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: widget.child,
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isDark
                  ? AppTheme.primary.withValues(alpha: 0.15)
                  : Colors.black.withValues(alpha: 0.05),
              width: 0.5,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (i) => _onTap(i, context),
          items: [
            _buildNavItem(Icons.monitor_heart_outlined, Icons.monitor_heart, 'Monitor', 0, currentIndex),
            _buildNavItem(Icons.history_outlined, Icons.history, 'History', 1, currentIndex),
            _buildNavItem(Icons.analytics_outlined, Icons.analytics, 'Reports', 2, currentIndex),
            _buildNavItem(Icons.settings_outlined, Icons.settings, 'Settings', 3, currentIndex),
          ],
        ),
      ),
    );
  }

  void _showSosOverlay(EmergencySosEvent event) {
    // If overlay already visible, rebuild it with the latest event.
    if (_sosEntry != null) {
      _removeSosOverlay();
    }
    _sosEntry = OverlayEntry(
      builder: (ctx) {
        return EmergencySosOverlay(
          event: event,
          onDismiss: () {
            ref.read(emergencySosControllerProvider.notifier).clear();
          },
        );
      },
    );
    Overlay.of(context, rootOverlay: true).insert(_sosEntry!);
  }

  void _removeSosOverlay() {
    _sosEntry?.remove();
    _sosEntry = null;
  }

  @override
  void dispose() {
    _removeSosOverlay();
    super.dispose();
  }

  BottomNavigationBarItem _buildNavItem(
    IconData inactive, IconData active, String label, int index, int current,
  ) {
    final isSelected = index == current;
    return BottomNavigationBarItem(
      icon: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.only(bottom: isSelected ? 2 : 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isSelected ? active : inactive),
            if (isSelected)
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 20,
                height: 3,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.5),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      label: label,
    );
  }
}
