import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:med_tech/models/user_model.dart';
import 'package:med_tech/services/auth_api_service.dart';
import 'package:med_tech/services/session_service.dart';
import 'package:med_tech/state/app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SessionService & Persistent Login Flow', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('SessionService saves, restores, and clears user session correctly', () async {
      const testUser = AppUser(
        id: 'buyer_test_1',
        name: 'Dr. Anita Desai',
        email: 'anita@maxcare.org',
        role: UserRole.buyer,
        hospitalName: 'Max Care Super-Specialty Hospital',
      );

      const testTokens = AuthTokens(
        accessToken: 'access_123',
        refreshToken: 'refresh_123',
        expiresIn: 3600,
      );

      // 1. Initial state: not logged in
      expect(await SessionService.instance.isLoggedIn(), isFalse);
      final initialSession = await SessionService.instance.restoreSession();
      expect(initialSession.user, isNull);

      // 2. Save session on login
      await SessionService.instance.saveSession(user: testUser, tokens: testTokens);
      expect(await SessionService.instance.isLoggedIn(), isTrue);

      // 3. Restore session across restarts
      final restored = await SessionService.instance.restoreSession();
      expect(restored.user, isNotNull);
      expect(restored.user!.id, 'buyer_test_1');
      expect(restored.user!.email, 'anita@maxcare.org');
      expect(restored.user!.hospitalName, 'Max Care Super-Specialty Hospital');
      expect(restored.tokens?.accessToken, 'access_123');

      // 4. Logout clears cache completely
      await SessionService.instance.clearSession();
      expect(await SessionService.instance.isLoggedIn(), isFalse);
      final afterLogout = await SessionService.instance.restoreSession();
      expect(afterLogout.user, isNull);
      expect(afterLogout.tokens, isNull);
    });

    test('AppState auto-saves session on login and purges on logout', () async {
      final state = AppState();

      const user = AppUser(
        id: 'vendor_test_1',
        name: 'Apex Solutions',
        email: 'vendor@apex.com',
        role: UserRole.vendor,
        companyName: 'Apex MedTech Solutions Ltd.',
      );

      state.loginAs(user);
      expect(state.currentUser?.id, 'vendor_test_1');

      // Allow async storage write to finish
      await Future<void>.delayed(const Duration(milliseconds: 20));

      // Verify persisted in cache
      final restored = await SessionService.instance.restoreSession();
      expect(restored.user?.id, 'vendor_test_1');
      expect(restored.user?.isVendor, isTrue);

      // Logout clears state and cache
      state.logout();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(state.currentUser, isNull);
      expect(await SessionService.instance.isLoggedIn(), isFalse);
    });
  });
}
