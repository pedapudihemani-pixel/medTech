import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_api_service.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/auth_widgets.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String resetToken;
  final String? email;
  final AppState appState;

  const ResetPasswordScreen({
    super.key,
    required this.resetToken,
    this.email,
    required this.appState,
  });

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _loading = false;
  bool _resetComplete = false;
  String? _error;
  String? _successMessage;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  Future<void> _submitNewPassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    final newPass = _passwordController.text;

    final res = await AuthApiService.instance.resetPassword(
      email: widget.email,
      resetToken: widget.resetToken,
      newPassword: newPass,
    );

    if (!mounted) return;

    if (res.success) {
      setState(() {
        _loading = false;
        _resetComplete = true;
        _successMessage = res.message.isNotEmpty
            ? res.message
            : 'Password updated successfully!';
      });
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          icon: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFE6F4EA),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: Color(0xFF137333),
              size: 30,
            ),
          ),
          title: Text(
            'Password Reset',
            style: GoogleFonts.manrope(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppTheme.midnightNavy,
            ),
          ),
          content: Text(
            'Your password has been reset successfully.\nPlease sign in with your new password.',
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
                _navigateToLogin();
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
    } else {
      setState(() {
        _loading = false;
        _error = res.message.isNotEmpty
            ? res.message
            : 'Failed to reset password. The link may have expired or is invalid.';
      });
    }
  }

  void _navigateToLogin() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AuthBackdrop(
        child: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
              physics: const BouncingScrollPhysics(),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header
                      const AuthHeader(
                        title: 'New Password',
                      ),
                      const SizedBox(height: 24),

                      // Card
                      AuthCard(
                        child: _resetComplete
                            ? _buildSuccessView()
                            : _buildFormView(),
                      ),
                      const SizedBox(height: 24),

                      // Footer link
                      Center(
                        child: GestureDetector(
                          onTap: _navigateToLogin,
                          child: Text(
                            'Remembered your password? Sign In',
                            style: GoogleFonts.manrope(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.deepTeal,
                            ),
                          ),
                        ),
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

  Widget _buildFormView() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Create a strong new password for your MED TECH account.',
            style: GoogleFonts.manrope(
              fontSize: 13,
              color: AppTheme.mutedSlate,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),

          // New password
          AuthField(
            label: 'New Password',
            controller: _passwordController,
            focusNode: _passwordFocus,
            icon: Icons.lock_outline_rounded,
            hint: '••••••••',
            obscure: _obscurePassword,
            textInputAction: TextInputAction.next,
            onFieldSubmitted: (_) => FocusScope.of(context).requestFocus(_confirmFocus),
            suffix: IconButton(
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: AppTheme.mutedSlate,
                size: 20,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Please enter a new password';
              if (v.length < 6) return 'Password must be at least 6 characters';
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Confirm password
          AuthField(
            label: 'Confirm New Password',
            controller: _confirmController,
            focusNode: _confirmFocus,
            icon: Icons.lock_reset_rounded,
            hint: '••••••••',
            obscure: _obscureConfirm,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submitNewPassword(),
            suffix: IconButton(
              icon: Icon(
                _obscureConfirm
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: AppTheme.mutedSlate,
                size: 20,
              ),
              onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Please confirm your new password';
              if (v != _passwordController.text) return 'Passwords do not match';
              return null;
            },
          ),

          if (_error != null) ...[
            const SizedBox(height: 14),
            AuthErrorBanner(message: _error!),
          ],

          const SizedBox(height: 24),
          AuthPrimaryButton(
            label: 'Update Password',
            loading: _loading,
            onPressed: _submitNewPassword,
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: const Color(0xFFE6F4EA),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFA8DAB5)),
          ),
          child: const Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF137333),
            size: 40,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Password Reset!',
          style: GoogleFonts.manrope(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppTheme.midnightNavy,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _successMessage ?? 'Your password has been updated. You can now sign in with your new password.',
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            fontSize: 13.5,
            color: AppTheme.mutedSlate,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 28),
        AuthPrimaryButton(
          label: 'Okay',
          onPressed: _navigateToLogin,
        ),
      ],
    );
  }
}
