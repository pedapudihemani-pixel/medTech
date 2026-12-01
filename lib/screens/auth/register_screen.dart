import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/user_model.dart';
import '../../services/auth_api_service.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/auth_widgets.dart';

/// Account creation for hospitals (buyers) and suppliers (vendors).
class RegisterScreen extends StatefulWidget {
  final AppState appState;
  final VoidCallback onRegisterSuccess;

  const RegisterScreen({
    super.key,
    required this.appState,
    required this.onRegisterSuccess,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const _businessTypes = ['Manufacturer', 'Authorized Distributor', 'Dealer / Reseller', 'Importer'];

  final _formKey = GlobalKey<FormState>();
  final _orgController = TextEditingController();
  final _addressController = TextEditingController();
  final _contactController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  final _orgFocus = FocusNode();
  final _addressFocus = FocusNode();
  final _contactFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  UserRole _role = UserRole.buyer;
  String _businessType = _businessTypes.first;
  bool _obscure = true;
  bool _agreed = false;
  bool _loading = false;
  String? _error;

  bool get _isVendor => _role == UserRole.vendor;

  @override
  void dispose() {
    for (final c in [
      _orgController,
      _addressController,
      _contactController,
      _emailController,
      _phoneController,
      _passwordController,
      _confirmController,
    ]) {
      c.dispose();
    }
    for (final f in [
      _orgFocus,
      _addressFocus,
      _contactFocus,
      _emailFocus,
      _phoneFocus,
      _passwordFocus,
      _confirmFocus,
    ]) {
      f.dispose();
    }
    super.dispose();
  }

  String? _required(String? v, String message) => (v == null || v.trim().isEmpty) ? message : null;

  Future<void> _createAccount() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreed) {
      setState(() => _error = 'Please accept the Terms of Use and Privacy Policy to continue.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final org = _orgController.text.trim();
    final name = _contactController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final address = _addressController.text.trim();
    final password = _passwordController.text;

    // 1. Register with NestJS backend API
    final res = _isVendor
        ? await AuthApiService.instance.registerVendor(
            companyName: org,
            businessType: _businessType,
            name: name,
            email: email,
            phone: phone,
            address: address,
            password: password,
          )
        : await AuthApiService.instance.registerBuyer(
            hospitalName: org,
            name: name,
            email: email,
            phone: phone,
            address: address,
            password: password,
          );

    if (!mounted) return;

    if (res.success && res.user != null) {
      setState(() => _loading = false);
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          icon: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppTheme.deepTeal.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.mark_email_read_rounded,
              color: AppTheme.deepTeal,
              size: 30,
            ),
          ),
          title: Text(
            'Registration Successful',
            style: GoogleFonts.manrope(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppTheme.midnightNavy,
            ),
          ),
          content: Text(
            'A verification link has been sent to your email address:\n$email\n\nPlease check your inbox and verify your email to activate your account.',
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              fontSize: 13,
              color: AppTheme.mutedSlate,
              height: 1.5,
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.deepTeal,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
              ),
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
              },
              child: Text(
                'Okay',
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      );
      return;
    }

    setState(() {
      _loading = false;
      _error = res.message.isNotEmpty
          ? res.message
          : 'Registration failed. Please check your connection and try again.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) return;
        Navigator.of(context).pop();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: AuthBackdrop(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            physics: const BouncingScrollPhysics(),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: AppTheme.borderGrey),
                        ),
                        icon: const Icon(Icons.arrow_back_rounded, size: 22, color: AppTheme.midnightNavy),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const AuthHeader(
                      title: 'Register',
                    ),
                    const SizedBox(height: 24),
                    AccountTypeSwitch(
                      value: _role,
                      onChanged: (r) => setState(() {
                        _role = r;
                        _error = null;
                      }),
                    ),
                    const SizedBox(height: 18),
                    AuthCard(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _sectionTitle(_isVendor ? 'Company details' : 'Hospital details'),
                            const SizedBox(height: 14),
                            AuthField(
                              label: _isVendor ? 'Company name' : 'Hospital name',
                              controller: _orgController,
                              focusNode: _orgFocus,
                              textInputAction: TextInputAction.next,
                              icon: _isVendor ? Icons.storefront_rounded : Icons.local_hospital_rounded,
                              hint: _isVendor ? 'e.g. Apex MedTech Solutions' : 'e.g. Metro General Hospital',
                              validator: (v) => _required(v, _isVendor ? 'Enter your company name' : 'Enter your hospital name'),
                            ),
                            if (_isVendor) ...[
                              const SizedBox(height: 16),
                              AuthDropdown(
                                label: 'Business type',
                                value: _businessType,
                                options: _businessTypes,
                                icon: Icons.category_outlined,
                                onChanged: (v) => setState(() => _businessType = v),
                              ),
                            ],
                            const SizedBox(height: 16),
                            AuthField(
                              label: _isVendor ? 'Business address' : 'Hospital address',
                              controller: _addressController,
                              focusNode: _addressFocus,
                              textInputAction: TextInputAction.next,
                              icon: Icons.location_on_outlined,
                              hint: 'City, State',
                              validator: (v) => _required(v, 'Enter your address'),
                            ),
                            const SizedBox(height: 24),
                            _sectionTitle('Contact & security'),
                            const SizedBox(height: 14),
                            AuthField(
                              label: 'Contact person',
                              controller: _contactController,
                              focusNode: _contactFocus,
                              textInputAction: TextInputAction.next,
                              icon: Icons.person_outline_rounded,
                              hint: 'Full name',
                              validator: (v) => _required(v, 'Enter the contact person\'s name'),
                            ),
                            const SizedBox(height: 16),
                            AuthField(
                              label: 'Work email',
                              controller: _emailController,
                              focusNode: _emailFocus,
                              textInputAction: TextInputAction.next,
                              icon: Icons.mail_outline_rounded,
                              hint: 'name@organisation.com',
                              keyboardType: TextInputType.emailAddress,
                              validator: (v) =>
                                  (v == null || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) ? 'Enter a valid email address' : null,
                            ),
                            const SizedBox(height: 16),
                            AuthField(
                              label: 'Phone number',
                              controller: _phoneController,
                              focusNode: _phoneFocus,
                              textInputAction: TextInputAction.next,
                              icon: Icons.phone_outlined,
                              hint: '9876543210',
                              keyboardType: TextInputType.phone,
                              maxLength: 10,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(10),
                              ],
                              validator: (v) {
                                final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                                if (digits.isEmpty) return 'Enter your phone number';
                                if (digits.length != 10) return 'Phone number must be exactly 10 digits';
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            AuthField(
                              label: 'Password',
                              controller: _passwordController,
                              focusNode: _passwordFocus,
                              textInputAction: TextInputAction.next,
                              onFieldSubmitted: (_) => FocusScope.of(context).requestFocus(_confirmFocus),
                              icon: Icons.lock_outline_rounded,
                              hint: 'At least 6 characters',
                              obscure: _obscure,
                              validator: (v) => (v == null || v.length < 6) ? 'Use at least 6 characters' : null,
                              suffix: IconButton(
                                icon: Icon(
                                  _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                  size: 20,
                                  color: AppTheme.mutedSlate,
                                ),
                                onPressed: () => setState(() => _obscure = !_obscure),
                              ),
                            ),
                            const SizedBox(height: 16),
                            AuthField(
                              label: 'Confirm password',
                              controller: _confirmController,
                              focusNode: _confirmFocus,
                              icon: Icons.lock_reset_rounded,
                              hint: 'Re-enter your password',
                              obscure: _obscure,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _createAccount(),
                              validator: (v) => v != _passwordController.text ? 'Passwords do not match' : null,
                            ),
                            const SizedBox(height: 18),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: Checkbox(
                                    value: _agreed,
                                    activeColor: AppTheme.careTeal,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                    onChanged: (v) => setState(() => _agreed = v ?? false),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'I agree to the Terms of Use and Privacy Policy',
                                    style: GoogleFonts.manrope(
                                      fontSize: 12.5,
                                      height: 1.35,
                                      fontWeight: FontWeight.w500,
                                      color: AppTheme.mutedSlate,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 14),
                              AuthErrorBanner(message: _error!),
                            ],
                            const SizedBox(height: 22),
                            AuthPrimaryButton(label: 'Create Account', loading: _loading, onPressed: _createAccount),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style: GoogleFonts.manrope(fontSize: 13, color: AppTheme.mutedSlate),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Text(
                            'Sign In',
                            style: GoogleFonts.manrope(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.careTeal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

  Widget _sectionTitle(String text) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(color: AppTheme.careTeal, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.inkTeal),
        ),
      ],
    );
  }
}
