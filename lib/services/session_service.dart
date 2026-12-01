import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'auth_api_service.dart';

/// Persistent session & local cache manager for MED TECH.
///
/// Features:
/// - Persists user profile and auth tokens locally on device using SharedPreferences.
/// - Once logged in, keeps session active across app launches.
/// - Clears all cache, tokens, and session flags completely upon logout.
/// - Native OS app uninstall automatically wipes the app storage sandbox.
class SessionService {
  SessionService._();
  static final SessionService instance = SessionService._();

  static const String _keyUser = 'med_tech_user_session';
  static const String _keyTokens = 'med_tech_auth_tokens';
  static const String _keyIsLoggedIn = 'med_tech_is_logged_in';
  static const String _keyServerUrl = 'med_tech_server_url';

  /// Save custom backend server URL for persistence across launches
  Future<void> saveServerUrl(String url) async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyServerUrl, url.trim());
    } catch (e) {
      debugPrint('Error saving server url: $e');
    }
  }

  /// Get saved custom backend server URL
  Future<String?> getServerUrl() async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyServerUrl);
    } catch (_) {
      return null;
    }
  }

  /// Save logged in user and tokens to persistent storage (local cache)
  Future<void> saveSession({required AppUser user, AuthTokens? tokens}) async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyUser, jsonEncode(user.toJson()));
      if (tokens != null) {
        await prefs.setString(
          _keyTokens,
          jsonEncode({
            'accessToken': tokens.accessToken,
            'refreshToken': tokens.refreshToken,
            'expiresIn': tokens.expiresIn,
          }),
        );
      } else {
        await prefs.remove(_keyTokens);
      }
      await prefs.setBool(_keyIsLoggedIn, true);
    } catch (e) {
      debugPrint('Error saving session cache: $e');
    }
  }

  /// Restore user session from persistent storage
  Future<({AppUser? user, AuthTokens? tokens})> restoreSession() async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      final prefs = await SharedPreferences.getInstance();
      final isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;
      if (!isLoggedIn) return (user: null, tokens: null);

      final userJsonStr = prefs.getString(_keyUser);
      if (userJsonStr == null || userJsonStr.isEmpty) {
        return (user: null, tokens: null);
      }

      final userMap = jsonDecode(userJsonStr) as Map<String, dynamic>;
      final user = AppUser.fromJson(userMap);

      AuthTokens? tokens;
      final tokensJsonStr = prefs.getString(_keyTokens);
      if (tokensJsonStr != null && tokensJsonStr.isNotEmpty) {
        final tokensMap = jsonDecode(tokensJsonStr) as Map<String, dynamic>;
        tokens = AuthTokens.fromJson(tokensMap);
      }

      return (user: user, tokens: tokens);
    } catch (e) {
      debugPrint('Error restoring session: $e');
      return (user: null, tokens: null);
    }
  }

  /// Completely clear all cache and stored user session data on logout
  Future<void> clearSession() async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyUser);
      await prefs.remove(_keyTokens);
      await prefs.setBool(_keyIsLoggedIn, false);
      await prefs.clear(); // Wipes all cached app preferences completely
    } catch (e) {
      debugPrint('Error clearing session cache: $e');
    }
  }

  /// Check if user is currently marked as logged in
  Future<bool> isLoggedIn() async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_keyIsLoggedIn) ?? false;
    } catch (_) {
      return false;
    }
  }
}
