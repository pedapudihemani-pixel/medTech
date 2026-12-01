import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import '../screens/auth/email_verification_screen.dart';
import '../screens/auth/reset_password_screen.dart';
import '../state/app_state.dart';

class DeepLinkService {
  DeepLinkService._();
  static final DeepLinkService instance = DeepLinkService._();

  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;

  GlobalKey<NavigatorState>? _navigatorKey;
  AppState? _appState;

  Uri? _pendingUri;
  String? _lastHandledToken;
  DateTime? _lastHandledTime;

  Future<void> initialize({
    required GlobalKey<NavigatorState> navigatorKey,
    required AppState appState,
  }) async {
    _navigatorKey = navigatorKey;
    _appState = appState;

    // 1. Listen for background & foreground deep links
    _linkSubscription?.cancel();
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (uri) {
        debugPrint('[DeepLinkService] Received stream link: $uri');
        handleUri(uri);
      },
      onError: (err) {
        debugPrint('[DeepLinkService] Error in link stream: $err');
      },
    );

    // 2. Handle cold start / initial link
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        debugPrint('[DeepLinkService] Received cold-start initial link: $initialUri');
        handleUri(initialUri);
      }
    } catch (e) {
      debugPrint('[DeepLinkService] Error getting initial link: $e');
    }

    // 3. Process any pending buffered link
    if (_pendingUri != null) {
      final uri = _pendingUri!;
      _pendingUri = null;
      handleUri(uri);
    }
  }

  void handleUri(Uri uri) {
    if (_navigatorKey?.currentState == null || _appState == null) {
      debugPrint('[DeepLinkService] Navigator not ready, buffering URI: $uri');
      _pendingUri = uri;
      return;
    }

    final path = uri.path.toLowerCase();
    final host = uri.host.toLowerCase();
    final token = uri.queryParameters['token']?.trim();

    debugPrint('[DeepLinkService] Routing URI scheme=${uri.scheme} host=$host path=$path token=$token');

    if (token == null || token.isEmpty) {
      debugPrint('[DeepLinkService] No token found in URI: $uri');
      return;
    }

    // Debounce to prevent duplicate screens if system delivers link twice
    final now = DateTime.now();
    if (_lastHandledToken == token &&
        _lastHandledTime != null &&
        now.difference(_lastHandledTime!).inSeconds < 3) {
      debugPrint('[DeepLinkService] Ignoring duplicate token within debounce window');
      return;
    }
    _lastHandledToken = token;
    _lastHandledTime = now;

    // Match /verify-email or medtech://verify-email
    if (path.contains('verify-email') || host == 'verify-email') {
      _openEmailVerificationScreen(token);
      return;
    }

    // Match /reset-password or medtech://reset-password
    if (path.contains('reset-password') || host == 'reset-password') {
      final email = uri.queryParameters['email']?.trim();
      _openResetPasswordScreen(token, email);
      return;
    }
  }

  void _openEmailVerificationScreen(String token) {
    final nav = _navigatorKey?.currentState;
    final state = _appState;
    if (nav == null || state == null) return;

    nav.push(
      MaterialPageRoute(
        builder: (_) => EmailVerificationScreen(
          token: token,
          appState: state,
        ),
      ),
    );
  }

  void _openResetPasswordScreen(String token, String? email) {
    final nav = _navigatorKey?.currentState;
    final state = _appState;
    if (nav == null || state == null) return;

    nav.push(
      MaterialPageRoute(
        builder: (_) => ResetPasswordScreen(
          resetToken: token,
          email: email,
          appState: state,
        ),
      ),
    );
  }

  void dispose() {
    _linkSubscription?.cancel();
    _linkSubscription = null;
  }
}
