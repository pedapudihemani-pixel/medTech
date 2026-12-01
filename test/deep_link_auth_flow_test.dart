import 'package:flutter_test/flutter_test.dart';
import 'package:med_tech/services/auth_api_service.dart';

void main() {
  group('Deep Link & App Link URI Parsing', () {
    test('extracts token and route from HTTPS App Link verify-email', () {
      final uri = Uri.parse('https://app.medtech.com/verify-email?token=sec_verify_token_98765');
      expect(uri.path, '/verify-email');
      expect(uri.queryParameters['token'], 'sec_verify_token_98765');
    });

    test('extracts token and route from custom scheme verify-email', () {
      final uri = Uri.parse('medtech://verify-email?token=sec_custom_token_12345');
      expect(uri.host, 'verify-email');
      expect(uri.queryParameters['token'], 'sec_custom_token_12345');
    });

    test('extracts token and route from HTTPS App Link reset-password', () {
      final uri = Uri.parse('https://app.medtech.com/reset-password?token=sec_reset_token_54321');
      expect(uri.path, '/reset-password');
      expect(uri.queryParameters['token'], 'sec_reset_token_54321');
    });

    test('extracts token and route from custom scheme reset-password', () {
      final uri = Uri.parse('medtech://reset-password?token=sec_custom_reset_67890');
      expect(uri.host, 'reset-password');
      expect(uri.queryParameters['token'], 'sec_custom_reset_67890');
    });

    test('extracts token when port and path prefix are included', () {
      final uri = Uri.parse('http://192.168.1.49:3000/verify-email?token=lan_test_token_111');
      expect(uri.path, '/verify-email');
      expect(uri.queryParameters['token'], 'lan_test_token_111');
    });
  });

  group('AuthApiService API Methods', () {
    test('verifyEmail with invalid/dummy token returns failure', () async {
      final res = await AuthApiService.instance.verifyEmail(token: 'non_existent_token_xyz');
      expect(res.success, isFalse);
      expect(res.message, isNotEmpty);
    });

    test('resetPassword with invalid/dummy token returns failure', () async {
      final res = await AuthApiService.instance.resetPassword(
        resetToken: 'invalid_reset_token_abc',
        newPassword: 'MyNewPassword123!',
      );
      expect(res.success, isFalse);
      expect(res.message, isNotEmpty);
    });

    test('AuthResponse holds verificationToken and verificationLink', () {
      const resp = AuthResponse(
        success: true,
        message: 'Registration successful',
        statusCode: 201,
        verificationToken: 'test_token_123',
        verificationLink: 'https://app.medtech.com/verify-email?token=test_token_123',
      );
      expect(resp.verificationToken, 'test_token_123');
      expect(resp.verificationLink, contains('test_token_123'));
    });
  });

  group('Phone Number Validation', () {
    String? validatePhone(String? v) {
      final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
      if (digits.isEmpty) return 'Enter your phone number';
      if (digits.length != 10) return 'Phone number must be exactly 10 digits';
      return null;
    }

    test('requires exactly 10 digits', () {
      expect(validatePhone(null), isNotNull);
      expect(validatePhone(''), isNotNull);
      expect(validatePhone('12345'), isNotNull);
      expect(validatePhone('987654321'), isNotNull); // 9 digits
      expect(validatePhone('98765432101'), isNotNull); // 11 digits
      expect(validatePhone('9876543210'), isNull); // 10 digits valid
      expect(validatePhone('98765 43210'), isNull); // 10 digits with space
    });
  });
}
