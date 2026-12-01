import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/auth/auth_bloc.dart';
import 'bloc/auth/auth_event.dart';
import 'bloc/auth/auth_state.dart';
import 'bloc/marketplace/marketplace_bloc.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/main_navigation.dart';
import 'state/app_state.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/auth_api_service.dart';
import 'services/deep_link_service.dart';
import 'services/fcm_notification_service.dart';
import 'services/session_service.dart';

class _AppHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    HttpOverrides.global = _AppHttpOverrides();
  }

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization warning: $e');
  }

  runApp(const MedTechApp());
}

class MedTechApp extends StatefulWidget {
  const MedTechApp({super.key});

  @override
  State<MedTechApp> createState() => _MedTechAppState();
}

class _MedTechAppState extends State<MedTechApp> {
  // Navigation flow: Splash → Onboarding → (Login if unauthenticated) → Main shell.
  int _appFlowStage = 0;

  final AppState _appState = AppState();
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final AuthBloc _authBloc = AuthBloc();
  final MarketplaceBloc _marketplaceBloc = MarketplaceBloc();

  @override
  void initState() {
    super.initState();
    _bootstrapApp();
  }

  Future<void> _bootstrapApp() async {
    // 1. Restore saved session first so auth tokens & user are active
    await _restoreSavedSession();

    // 2. Initialize FCM & Local Notifications
    await FcmNotificationService.instance.initialize(
      appState: _appState,
      navigatorKey: _navigatorKey,
    );

    // 3. Immediately register device token with backend
    if (_appState.currentUser != null) {
      await FcmNotificationService.instance.syncTokenWithBackend();
    }

    // 4. Initialize Deep Link & App Link listener
    await DeepLinkService.instance.initialize(
      navigatorKey: _navigatorKey,
      appState: _appState,
    );
  }

  Future<void> _restoreSavedSession() async {
    await AuthApiService.instance.init();
    final session = await SessionService.instance.restoreSession();
    if (session.user != null) {
      _appState.restoreUser(session.user!, tokens: session.tokens);
      _authBloc.add(SignInEvent(session.user!));
    }
  }

  @override
  void dispose() {
    DeepLinkService.instance.dispose();
    _appState.dispose();
    _authBloc.close();
    _marketplaceBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<MarketplaceBloc>.value(value: _marketplaceBloc),
      ],
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          return MaterialApp(
            title: 'MED TECH - B2B Medical Procurement Marketplace',
            navigatorKey: _navigatorKey,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            home: _buildCurrentScreen(),
          );
        },
      ),
    );
  }

  Widget _buildCurrentScreen() {
    switch (_appFlowStage) {
      case 0:
        return SplashScreen(
          onFinish: () => setState(() => _appFlowStage = 1),
        );
      case 1:
        return OnboardingScreen(
          onFinish: () {
            // Once user taps "Get Started" on OnboardingScreen:
            // If already logged in: bypass login and navigate directly to Dashboard
            // If not logged in: navigate to LoginScreen
            setState(() {
              if (_appState.currentUser != null) {
                _appFlowStage = 3;
              } else {
                _appFlowStage = 2;
              }
            });
          },
        );
      case 2:
        return LoginScreen(
          appState: _appState,
          onLoginSuccess: () => setState(() => _appFlowStage = 3),
        );
      default:
        return MainNavigationShell(
          appState: _appState,
          onLogout: () {
            _authBloc.add(const SignOutEvent());
            setState(() => _appFlowStage = 2);
          },
        );
    }
  }
}
