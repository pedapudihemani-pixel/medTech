import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import 'session_service.dart';

class AuthTokens {
  final String accessToken;
  final String refreshToken;
  final int expiresIn;

  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
  });

  factory AuthTokens.fromJson(Map<String, dynamic> json) {
    return AuthTokens(
      accessToken: json['accessToken']?.toString() ?? '',
      refreshToken: json['refreshToken']?.toString() ?? '',
      expiresIn: json['expiresIn'] is int
          ? json['expiresIn'] as int
          : int.tryParse(json['expiresIn']?.toString() ?? '86400') ?? 86400,
    );
  }
}

class AuthResponse {
  final bool success;
  final String message;
  final AppUser? user;
  final AuthTokens? tokens;
  final int statusCode;
  final bool isNetworkError;
  final String? verificationToken;
  final String? verificationLink;

  const AuthResponse({
    required this.success,
    required this.message,
    this.user,
    this.tokens,
    required this.statusCode,
    this.isNetworkError = false,
    this.verificationToken,
    this.verificationLink,
  });
}

class AuthApiService {
  AuthApiService._();
  static final AuthApiService instance = AuthApiService._();

  static const List<String> candidateBaseUrls = [
    'http://192.168.1.49:3000/api/v1',
    'http://localhost:3000/api/v1',
    'http://192.168.1.43:3000/api/v1',
    'http://192.168.70.253:3000/api/v1',
    'http://10.0.2.2:3000/api/v1',
    'http://127.0.0.1:3000/api/v1',
  ];

  static String _resolveDefaultBaseUrl() {
    if (kIsWeb) return 'http://localhost:3000/api/v1';
    try {
      if (Platform.isAndroid) return 'http://localhost:3000/api/v1';
    } catch (_) {}
    return 'http://localhost:3000/api/v1';
  }

  String baseUrl = _resolveDefaultBaseUrl();

  Future<void> init() async {
    final saved = await SessionService.instance.getServerUrl();
    if (saved != null && saved.isNotEmpty) {
      baseUrl = saved;
    }
    _autoDiscoverWorkingBaseUrl();
  }

  Future<void> _autoDiscoverWorkingBaseUrl() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/categories')).timeout(const Duration(milliseconds: 1500));
      if (res.statusCode > 0) return;
    } catch (_) {}

    for (final candidate in candidateBaseUrls) {
      if (candidate == baseUrl) continue;
      try {
        final res = await http.get(Uri.parse('$candidate/categories')).timeout(const Duration(milliseconds: 1500));
        if (res.statusCode > 0) {
          baseUrl = candidate;
          debugPrint('[AuthApiService] Auto-switched to active backend at $candidate');
          await SessionService.instance.saveServerUrl(candidate);
          return;
        }
      } catch (_) {}
    }
  }

  AuthTokens? _tokens;
  AuthTokens? get currentTokens => _tokens;

  void setTokens(AuthTokens? tokens) {
    _tokens = tokens;
  }

  void clearTokens() {
    _tokens = null;
  }

  Map<String, String> get _publicHeaders => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Map<String, String> get _authHeaders => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_tokens != null && _tokens!.accessToken.isNotEmpty)
          'Authorization': 'Bearer ${_tokens!.accessToken}',
      };

  Future<http.Response> postWithFallback(
    String path, {
    Map<String, String>? headers,
    Object? body,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    // 1. Try current baseUrl first
    try {
      final res = await http
          .post(Uri.parse('$baseUrl$path'), headers: headers, body: body)
          .timeout(timeout);
      return res;
    } catch (_) {}

    // 2. Probe candidate hosts
    for (final candidate in candidateBaseUrls) {
      if (candidate == baseUrl) continue;
      try {
        final res = await http
            .post(Uri.parse('$candidate$path'), headers: headers, body: body)
            .timeout(const Duration(seconds: 4));
        if (res.statusCode > 0) {
          baseUrl = candidate;
          SessionService.instance.saveServerUrl(candidate);
          return res;
        }
      } catch (_) {}
    }

    // 3. Last attempt on current baseUrl to yield the exact exception
    return await http
        .post(Uri.parse('$baseUrl$path'), headers: headers, body: body)
        .timeout(timeout);
  }

  Future<http.Response> getWithFallback(
    String path, {
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 8),
  }) async {
    try {
      return await http
          .get(Uri.parse('$baseUrl$path'), headers: headers)
          .timeout(timeout);
    } catch (_) {}

    for (final candidate in candidateBaseUrls) {
      if (candidate == baseUrl) continue;
      try {
        final res = await http
            .get(Uri.parse('$candidate$path'), headers: headers)
            .timeout(const Duration(seconds: 3));
        if (res.statusCode > 0) {
          baseUrl = candidate;
          SessionService.instance.saveServerUrl(candidate);
          return res;
        }
      } catch (_) {}
    }

    return await http
        .get(Uri.parse('$baseUrl$path'), headers: headers)
        .timeout(timeout);
  }

  Future<bool> testConnection(String candidateUrl) async {
    try {
      final cleanUrl = candidateUrl.trim().replaceAll(RegExp(r'/+$'), '');
      final res = await http
          .get(Uri.parse('$cleanUrl/categories'))
          .timeout(const Duration(seconds: 4));
      if (res.statusCode > 0) {
        baseUrl = cleanUrl;
        await SessionService.instance.saveServerUrl(cleanUrl);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 1. POST /auth/login
  // ─────────────────────────────────────────────────────────────────────────
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final payload = jsonEncode({
      'email': email.trim(),
      'password': password,
    });

    try {
      final res = await postWithFallback('/auth/login', headers: _publicHeaders, body: payload);

      final body = _tryDecode(res.body);
      final success = res.statusCode == 200 && (body['success'] == true || body['data'] != null);
      final msg = body['message']?.toString() ?? (success ? 'Login successful' : 'Login failed');

      if (success && body['data'] != null) {
        final data = body['data'] as Map<String, dynamic>;
        AuthTokens? tokens;
        if (data['tokens'] != null) {
          tokens = AuthTokens.fromJson(data['tokens'] as Map<String, dynamic>);
          _tokens = tokens;
        }
        AppUser? user;
        if (data['user'] != null) {
          user = AppUser.fromJson(data['user'] as Map<String, dynamic>);
        }
        final verificationToken = data['verificationToken']?.toString();
        final verificationLink = data['verificationLink']?.toString();
        return AuthResponse(
          success: true,
          message: msg,
          user: user,
          tokens: tokens,
          statusCode: res.statusCode,
          verificationToken: verificationToken,
          verificationLink: verificationLink,
        );
      }

      return AuthResponse(
        success: false,
        message: msg,
        statusCode: res.statusCode,
      );
    } catch (e) {
      return AuthResponse(
        success: false,
        message: 'Could not connect to authentication server ($e)',
        statusCode: 0,
        isNetworkError: true,
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 2. POST /auth/register/buyer
  // ─────────────────────────────────────────────────────────────────────────
  Future<AuthResponse> registerBuyer({
    required String hospitalName,
    required String name,
    required String email,
    required String phone,
    required String address,
    required String password,
    String? hospitalRegNo,
    int? bedCount,
  }) async {
    final payload = jsonEncode({
      'hospitalName': hospitalName.trim(),
      'name': name.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      'address': address.trim(),
      'password': password,
      if (hospitalRegNo != null && hospitalRegNo.trim().isNotEmpty)
        'hospitalRegNo': hospitalRegNo.trim(),
      if (bedCount != null) 'bedCount': bedCount,
    });

    try {
      final res = await postWithFallback('/auth/register/buyer', headers: _publicHeaders, body: payload);

      final body = _tryDecode(res.body);
      final success = (res.statusCode == 201 || res.statusCode == 200) &&
          (body['success'] == true || body['data'] != null);
      final msg = body['message']?.toString() ??
          (success ? 'Hospital account registered successfully' : 'Registration failed');

      if (success && body['data'] != null) {
        final data = body['data'] as Map<String, dynamic>;
        AuthTokens? tokens;
        if (data['tokens'] != null) {
          tokens = AuthTokens.fromJson(data['tokens'] as Map<String, dynamic>);
          _tokens = tokens;
        }
        AppUser? user;
        if (data['user'] != null) {
          user = AppUser.fromJson(data['user'] as Map<String, dynamic>);
        }
        final verificationToken = data['verificationToken']?.toString();
        final verificationLink = data['verificationLink']?.toString();
        return AuthResponse(
          success: true,
          message: msg,
          user: user,
          tokens: tokens,
          statusCode: res.statusCode,
          verificationToken: verificationToken,
          verificationLink: verificationLink,
        );
      }

      return AuthResponse(
        success: false,
        message: msg,
        statusCode: res.statusCode,
      );
    } catch (e) {
      return AuthResponse(
        success: false,
        message: 'Could not connect to registration server ($e)',
        statusCode: 0,
        isNetworkError: true,
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 3. POST /auth/register/vendor
  // ─────────────────────────────────────────────────────────────────────────
  Future<AuthResponse> registerVendor({
    required String companyName,
    required String businessType,
    required String name,
    required String email,
    required String phone,
    required String address,
    required String password,
    List<String>? certifications,
    String? gstin,
  }) async {
    final payload = jsonEncode({
      'companyName': companyName.trim(),
      'businessType': businessType.trim(),
      'name': name.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      'address': address.trim(),
      'password': password,
      if (certifications != null && certifications.isNotEmpty)
        'certifications': certifications,
      if (gstin != null && gstin.trim().isNotEmpty) 'gstin': gstin.trim(),
    });

    try {
      final res = await postWithFallback('/auth/register/vendor', headers: _publicHeaders, body: payload);

      final body = _tryDecode(res.body);
      final success = (res.statusCode == 201 || res.statusCode == 200) &&
          (body['success'] == true || body['data'] != null);
      final msg = body['message']?.toString() ??
          (success ? 'Vendor account registered successfully' : 'Registration failed');

      if (success && body['data'] != null) {
        final data = body['data'] as Map<String, dynamic>;
        AuthTokens? tokens;
        if (data['tokens'] != null) {
          tokens = AuthTokens.fromJson(data['tokens'] as Map<String, dynamic>);
          _tokens = tokens;
        }
        AppUser? user;
        if (data['user'] != null) {
          user = AppUser.fromJson(data['user'] as Map<String, dynamic>);
        }
        final verificationToken = data['verificationToken']?.toString();
        final verificationLink = data['verificationLink']?.toString();
        return AuthResponse(
          success: true,
          message: msg,
          user: user,
          tokens: tokens,
          statusCode: res.statusCode,
          verificationToken: verificationToken,
          verificationLink: verificationLink,
        );
      }

      return AuthResponse(
        success: false,
        message: msg,
        statusCode: res.statusCode,
      );
    } catch (e) {
      return AuthResponse(
        success: false,
        message: 'Could not connect to registration server ($e)',
        statusCode: 0,
        isNetworkError: true,
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 4. POST /auth/forgot-password
  // ─────────────────────────────────────────────────────────────────────────
  Future<AuthResponse> forgotPassword({required String email}) async {
    final payload = jsonEncode({'email': email.trim()});

    try {
      final res = await postWithFallback('/auth/forgot-password', headers: _publicHeaders, body: payload);

      final body = _tryDecode(res.body);
      final success = res.statusCode == 200 && (body['success'] == true || body['message'] != null);
      final msg = body['message']?.toString() ??
          (success ? 'Password reset instructions sent to your email' : 'Request failed');

      return AuthResponse(
        success: success,
        message: msg,
        statusCode: res.statusCode,
      );
    } catch (e) {
      return AuthResponse(
        success: false,
        message: 'Could not connect to server ($e)',
        statusCode: 0,
        isNetworkError: true,
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 5. POST /auth/reset-password
  // ─────────────────────────────────────────────────────────────────────────
  Future<AuthResponse> resetPassword({
    String? email,
    required String resetToken,
    required String newPassword,
  }) async {
    final Map<String, dynamic> data = {
      'resetToken': resetToken.trim(),
      'newPassword': newPassword,
    };
    if (email != null && email.trim().isNotEmpty) {
      data['email'] = email.trim();
    }
    final payload = jsonEncode(data);

    try {
      final res = await postWithFallback('/auth/reset-password', headers: _publicHeaders, body: payload);

      final body = _tryDecode(res.body);
      final success = res.statusCode == 200 && (body['success'] == true || body['message'] != null);
      final msg = body['message']?.toString() ??
          (success ? 'Password has been reset successfully' : 'Password reset failed');

      return AuthResponse(
        success: success,
        message: msg,
        statusCode: res.statusCode,
      );
    } catch (e) {
      return AuthResponse(
        success: false,
        message: 'Could not connect to server ($e)',
        statusCode: 0,
        isNetworkError: true,
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // POST /auth/verify-email
  // ─────────────────────────────────────────────────────────────────────────
  Future<AuthResponse> verifyEmail({required String token}) async {
    final payload = jsonEncode({'token': token.trim()});

    try {
      final res = await postWithFallback('/auth/verify-email', headers: _publicHeaders, body: payload);

      final body = _tryDecode(res.body);
      final success = res.statusCode == 200 && (body['success'] == true || body['data'] != null);
      final msg = body['message']?.toString() ??
          (success ? 'Email verified successfully' : 'Email verification failed');

      AppUser? user;
      if (body['data'] != null && body['data']['user'] != null) {
        user = AppUser.fromJson(body['data']['user'] as Map<String, dynamic>);
      }

      return AuthResponse(
        success: success,
        message: msg,
        user: user,
        statusCode: res.statusCode,
      );
    } catch (e) {
      return AuthResponse(
        success: false,
        message: 'Could not connect to server ($e)',
        statusCode: 0,
        isNetworkError: true,
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // POST /auth/resend-verification
  // ─────────────────────────────────────────────────────────────────────────
  Future<AuthResponse> resendVerification({required String email}) async {
    final payload = jsonEncode({'email': email.trim()});

    try {
      final res = await postWithFallback('/auth/resend-verification', headers: _publicHeaders, body: payload);

      final body = _tryDecode(res.body);
      final success = res.statusCode == 200 && (body['success'] == true || body['message'] != null);
      final msg = body['message']?.toString() ??
          (success ? 'Verification link sent to your email' : 'Failed to send verification link');

      return AuthResponse(
        success: success,
        message: msg,
        statusCode: res.statusCode,
      );
    } catch (e) {
      return AuthResponse(
        success: false,
        message: 'Could not connect to server ($e)',
        statusCode: 0,
        isNetworkError: true,
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 6. POST /auth/refresh-token
  // ─────────────────────────────────────────────────────────────────────────
  Future<AuthResponse> refreshToken() async {
    if (_tokens == null || _tokens!.refreshToken.isEmpty) {
      return const AuthResponse(
        success: false,
        message: 'No refresh token available',
        statusCode: 400,
      );
    }

    final payload = jsonEncode({'refreshToken': _tokens!.refreshToken});

    try {
      final res = await postWithFallback('/auth/refresh-token', headers: _publicHeaders, body: payload);

      final body = _tryDecode(res.body);
      final success = res.statusCode == 200 && (body['success'] == true || body['data'] != null);
      final msg = body['message']?.toString() ?? (success ? 'Token refreshed' : 'Refresh failed');

      if (success && body['data'] != null && body['data']['tokens'] != null) {
        _tokens = AuthTokens.fromJson(body['data']['tokens'] as Map<String, dynamic>);
        return AuthResponse(
          success: true,
          message: msg,
          tokens: _tokens,
          statusCode: res.statusCode,
        );
      }

      return AuthResponse(
        success: false,
        message: msg,
        statusCode: res.statusCode,
      );
    } catch (e) {
      return AuthResponse(
        success: false,
        message: 'Could not refresh token ($e)',
        statusCode: 0,
        isNetworkError: true,
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 7. GET /auth/me
  // ─────────────────────────────────────────────────────────────────────────
  Future<AuthResponse> getMe() async {
    final uri = Uri.parse('$baseUrl/auth/me');

    try {
      final res = await http.get(uri, headers: _authHeaders).timeout(const Duration(seconds: 10));
      final body = _tryDecode(res.body);
      final success = res.statusCode == 200 && (body['success'] == true || body['data'] != null);
      final msg = body['message']?.toString() ?? (success ? 'Profile fetched' : 'Fetch failed');

      if (success && body['data'] != null && body['data']['user'] != null) {
        final user = AppUser.fromJson(body['data']['user'] as Map<String, dynamic>);
        return AuthResponse(
          success: true,
          message: msg,
          user: user,
          statusCode: res.statusCode,
        );
      }

      return AuthResponse(
        success: false,
        message: msg,
        statusCode: res.statusCode,
      );
    } catch (e) {
      return AuthResponse(
        success: false,
        message: 'Could not fetch profile ($e)',
        statusCode: 0,
        isNetworkError: true,
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 8. PUT /auth/profile
  // ─────────────────────────────────────────────────────────────────────────
  Future<AuthResponse> updateProfile({
    Map<String, dynamic>? updates,
    String? name,
    String? phone,
    String? address,
    String? avatarUrl,
    String? hospitalName,
    int? bedCount,
    String? hospitalRegNo,
    String? companyName,
    String? businessType,
    List<String>? certifications,
    String? gstin,
  }) async {
    final payloadMap = <String, dynamic>{
      if (updates != null) ...updates,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (address != null) 'address': address,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      if (hospitalName != null) 'hospitalName': hospitalName,
      if (bedCount != null) 'bedCount': bedCount,
      if (hospitalRegNo != null) 'hospitalRegNo': hospitalRegNo,
      if (companyName != null) 'companyName': companyName,
      if (businessType != null) 'businessType': businessType,
      if (certifications != null) 'certifications': certifications,
      if (gstin != null) 'gstin': gstin,
    };

    final uri = Uri.parse('$baseUrl/auth/profile');
    final payload = jsonEncode(payloadMap);

    try {
      final res = await http
          .put(uri, headers: _authHeaders, body: payload)
          .timeout(const Duration(seconds: 10));

      final body = _tryDecode(res.body);
      final success = res.statusCode == 200 && (body['success'] == true || body['data'] != null);
      final msg = body['message']?.toString() ?? (success ? 'Profile updated' : 'Update failed');

      if (success && body['data'] != null && body['data']['user'] != null) {
        final user = AppUser.fromJson(body['data']['user'] as Map<String, dynamic>);
        return AuthResponse(
          success: true,
          message: msg,
          user: user,
          statusCode: res.statusCode,
        );
      }

      return AuthResponse(
        success: false,
        message: msg,
        statusCode: res.statusCode,
      );
    } catch (e) {
      return AuthResponse(
        success: false,
        message: 'Could not update profile ($e)',
        statusCode: 0,
        isNetworkError: true,
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 9. POST /auth/logout
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    try {
      final uri = Uri.parse('$baseUrl/auth/logout');
      final payload = jsonEncode({
        if (_tokens != null && _tokens!.refreshToken.isNotEmpty)
          'refreshToken': _tokens!.refreshToken,
      });
      await http.post(uri, headers: _authHeaders, body: payload).timeout(const Duration(seconds: 4));
    } catch (_) {
      // Best-effort logout notification
    } finally {
      clearTokens();
    }
  }

  Map<String, dynamic> _tryDecode(String raw) {
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return {'message': raw};
    }
  }
}
