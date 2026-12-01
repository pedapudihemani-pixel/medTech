import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_api_service.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/auth_widgets.dart';

class EmailVerificationScreen extends StatefulWidget {
  final String token;
  final AppState appState;
  final VoidCallback? onVerified;

  const EmailVerificationScreen({
    super.key,
    required this.token,
    required this.appState,
    this.onVerified,
  });

  @override
  State<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  bool _verifying = true;
  bool _success = false;
  String? _errorMessage;
  String? _successMessage;

  @override
  void initState() {
    super.initState();
    _performVerification();
  }

  Future<void> _performVerification() async {
    setState(() {
      _verifying = true;
      _errorMessage = null;
    });

    final res = await AuthApiService.instance.verifyEmail(token: widget.token);

    if (!mounted) return;

    if (res.success) {
      setState(() {
        _verifying = false;
        _success = true;
        _successMessage = res.message.isNotEmpty
            ? res.message
            : 'Email verified successfully! You can now sign in.';
      });
      widget.onVerified?.call();
    } else {
      setState(() {
        _verifying = false;
        _success = false;
        _errorMessage = res.message.isNotEmpty
            ? res.message
            : 'Invalid or expired email verification link.';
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
                        title: 'Email Verification',
                      ),
                      const SizedBox(height: 24),

                      // Card
                      AuthCard(
                        child: _verifying
                            ? _buildVerifyingView()
                            : _success
                                ? _buildSuccessView()
                                : _buildErrorView(),
                      ),
                      const SizedBox(height: 24),

                      // Footer link
                      Center(
                        child: GestureDetector(
                          onTap: _navigateToLogin,
                          child: Text(
                            'Return to Sign In',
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

  Widget _buildVerifyingView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 16),
        Container(
          width: 72,
          height: 72,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.deepTeal.withValues(alpha: 0.1),
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.deepTealBorder),
          ),
          child: const CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.deepTeal),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Verifying Your Email...',
          style: GoogleFonts.manrope(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppTheme.midnightNavy,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Connecting to MED TECH secure servers to confirm your healthcare credentials.',
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            fontSize: 13,
            color: AppTheme.mutedSlate,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 16),
      ],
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
          'Email Verified!',
          style: GoogleFonts.manrope(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppTheme.midnightNavy,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _successMessage ?? 'Your email has been verified successfully. Your MED TECH account is now active.',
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

  Widget _buildErrorView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: const Color(0xFFFDE8E8),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFF8B4B4)),
          ),
          child: const Icon(
            Icons.error_outline_rounded,
            color: Color(0xFF9B1C1C),
            size: 40,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Verification Failed',
          style: GoogleFonts.manrope(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppTheme.midnightNavy,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _errorMessage ?? 'This verification link is invalid or has expired.',
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            fontSize: 13.5,
            color: AppTheme.mutedSlate,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),
        AuthPrimaryButton(
          label: 'Retry Verification',
          onPressed: _performVerification,
        ),
        const SizedBox(height: 14),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            side: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          onPressed: _navigateToLogin,
          child: Text(
            'Back to Sign In',
            style: GoogleFonts.manrope(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.midnightNavy,
            ),
          ),
        ),
      ],
    );
  }
}
