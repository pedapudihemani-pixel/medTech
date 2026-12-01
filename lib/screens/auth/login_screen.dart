import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_event.dart';
import '../../services/auth_api_service.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/auth_widgets.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

/// Email + password sign-in. The account type (hospital buyer or vendor) is
/// taken from the account itself, so no role selection is needed.
class LoginScreen extends StatefulWidget {
  final AppState appState;
  final VoidCallback onLoginSuccess;

  const LoginScreen({
    super.key,
    required this.appState,
    required this.onLoginSuccess,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;
  DateTime? _lastBackPressTime;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    // 1. Authenticate with NestJS backend API
    final res = await AuthApiService.instance.login(
      email: email,
      password: password,
    );

    if (!mounted) return;

    if (res.success && res.user != null) {
      widget.appState.loginAs(res.user!, tokens: res.tokens);
      context.read<AuthBloc>().add(SignInEvent(res.user!));
      setState(() => _loading = false);
      widget.onLoginSuccess();
      return;
    }

    setState(() {
      _loading = false;
      _error = res.message.isNotEmpty
          ? res.message
          : 'Incorrect email or password. Please try again.';
    });
  }

  void _openRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RegisterScreen(
          appState: widget.appState,
          onRegisterSuccess: widget.onLoginSuccess,
        ),
      ),
    );
  }

  Future<void> _resendVerification() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your email above to resend verification link.')),
      );
      return;
    }
    final res = await AuthApiService.instance.resendVerification(email: email);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res.message),
        backgroundColor: res.success ? AppTheme.deepTeal : AppTheme.midnightNavy,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;

        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop();
          return;
        }

        final now = DateTime.now();
        if (_lastBackPressTime == null ||
            now.difference(_lastBackPressTime!) > const Duration(seconds: 2)) {
          _lastBackPressTime = now;
          ScaffoldMessenger.of(context).removeCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Press back again to exit MED TECH',
                    style: GoogleFonts.manrope(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              backgroundColor: AppTheme.midnightNavy,
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              duration: const Duration(seconds: 2),
            ),
          );
          return;
        }

        await SystemNavigator.pop();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: AuthBackdrop(
            child: SafeArea(
              child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 48 > 0 ? constraints.maxHeight - 48 : 0,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                      const AuthHeader(
                        title: 'Sign In',
                      ),
                      const SizedBox(height: 22),
                      AuthCard(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AuthField(
                                label: 'Email',
                                controller: _emailController,
                                icon: Icons.mail_outline_rounded,
                                hint: 'Enter your email',
                                keyboardType: TextInputType.emailAddress,
                                validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email address' : null,
                              ),
                              const SizedBox(height: 18),
                              AuthField(
                                label: 'Password',
                                controller: _passwordController,
                                icon: Icons.lock_outline_rounded,
                                hint: 'Enter your password',
                                obscure: _obscure,
                                textInputAction: TextInputAction.done,
                                validator: (v) => (v == null || v.isEmpty) ? 'Enter your password' : null,
                                suffix: IconButton(
                                  icon: Icon(
                                    _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                    size: 20,
                                    color: AppTheme.mutedSlate,
                                  ),
                                  onPressed: () => setState(() => _obscure = !_obscure),
                                ),
                                trailingLabel: GestureDetector(
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ForgotPasswordScreen(appState: widget.appState),
                                    ),
                                  ),
                                  child: Text(
                                    'Forgot password?',
                                    style: GoogleFonts.manrope(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.deepTeal,
                                    ),
                                  ),
                                ),
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: 14),
                                AuthErrorBanner(message: _error!),
                                if (_error!.toLowerCase().contains('verify')) ...[
                                  const SizedBox(height: 6),
                                  TextButton.icon(
                                    icon: const Icon(Icons.mark_email_unread_rounded, size: 16, color: AppTheme.deepTeal),
                                    label: const Text(
                                      'Resend Verification Email',
                                      style: TextStyle(color: AppTheme.deepTeal, fontSize: 12, fontWeight: FontWeight.w700),
                                    ),
                                    onPressed: _resendVerification,
                                  ),
                                ],
                              ],
                              const SizedBox(height: 24),
                              AuthPrimaryButton(label: 'Sign In', loading: _loading, onPressed: _signIn),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'New to MED TECH? ',
                            style: GoogleFonts.manrope(fontSize: 13, color: AppTheme.mutedSlate),
                          ),
                          GestureDetector(
                            onTap: _openRegister,
                            child: Text(
                              'Register',
                              style: GoogleFonts.manrope(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.deepTeal,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ),
  ),
);
  }
}
