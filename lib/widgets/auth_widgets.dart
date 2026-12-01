import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';
import 'med_tech_logo.dart';

/// Soft medical page background with floating ambient bubbles shared by auth screens.
class AuthBackdrop extends StatefulWidget {
  final Widget child;

  const AuthBackdrop({super.key, required this.child});

  @override
  State<AuthBackdrop> createState() => _AuthBackdropState();
}

class _AuthBackdropState extends State<AuthBackdrop> with SingleTickerProviderStateMixin {
  late final AnimationController _bubbleController;

  @override
  void initState() {
    super.initState();
    _bubbleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bubbleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFFE8F4F8),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFE0F4F4), // Fresh soft medical mint
            Color(0xFFE7F3F8), // Subtle cyan ice
            Color(0xFFDFEDF7), // Gentle royal sky tint
          ],
          stops: [0.0, 0.45, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Ambient soft top-left deep teal radial glow
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.deepTeal.withValues(alpha: 0.12),
                    AppTheme.deepTeal.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          // Ambient soft bottom-right amber gold glow
          Positioned(
            bottom: -90,
            right: -90,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.amberGold.withValues(alpha: 0.09),
                    AppTheme.amberGold.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),

          // Floating translucent medical glass bubbles
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _bubbleController,
              builder: (context, _) {
                final v = _bubbleController.value;
                final dy1 = (v * 16) - 8;
                final dy2 = ((1.0 - v) * 20) - 10;
                final dy3 = (v * 12) - 6;

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    // Bubble 1: Upper-left subtle frosted bubble
                    Positioned(
                      top: 15 + dy1,
                      left: -30,
                      child: const _GlassBubble(size: 80, tint: Color(0xFF078F91)),
                    ),
                    // Bubble 2: Upper-right soft light amber bubble
                    Positioned(
                      top: 50 + dy2,
                      right: -20,
                      child: const _GlassBubble(size: 65, tint: Color(0xFFFBBF24)),
                    ),
                    // Bubble 3: Mid-left small floating ice-cyan bubble
                    Positioned(
                      top: 230 + dy3,
                      left: -12,
                      child: const _GlassBubble(size: 40, tint: Color(0xFF38BDF8)),
                    ),
                    // Bubble 4: Mid-right small floating mint bubble
                    Positioned(
                      top: 310 + dy1,
                      right: -10,
                      child: const _GlassBubble(size: 45, tint: Color(0xFF078F91)),
                    ),
                    // Bubble 5: Lower-left perimeter floating bubble
                    Positioned(
                      bottom: 80 + dy2,
                      left: -35,
                      child: const _GlassBubble(size: 85, tint: Color(0xFF38BDF8)),
                    ),
                    // Bubble 6: Lower-right corner floating bubble (clear of footer text)
                    Positioned(
                      bottom: -15 + dy1,
                      right: -30,
                      child: const _GlassBubble(size: 80, tint: Color(0xFF078F91)),
                    ),
                    // Bubble 7: Tiny soft amber pearl bubble near bottom edge
                    Positioned(
                      bottom: 15 + dy3,
                      left: 15,
                      child: const _GlassBubble(size: 34, tint: Color(0xFFFBBF24)),
                    ),
                    // Bubble 8: Tiny pearl bubble in upper corner
                    Positioned(
                      top: 130 + dy2,
                      right: 35,
                      child: const _GlassBubble(size: 26, tint: Color(0xFF38BDF8)),
                    ),
                  ],
                );
              },
            ),
          ),

          widget.child,
        ],
      ),
    );
  }
}

/// Translucent 3D-styled medical glass bubble with specular reflections (light, pristine style).
class _GlassBubble extends StatelessWidget {
  final double size;
  final Color? tint;

  const _GlassBubble({required this.size, this.tint});

  @override
  Widget build(BuildContext context) {
    final bubbleTint = tint ?? const Color(0xFF078F91);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.35, -0.35),
          radius: 0.85,
          colors: [
            Colors.white.withValues(alpha: 0.90),
            bubbleTint.withValues(alpha: 0.08),
            bubbleTint.withValues(alpha: 0.02),
          ],
          stops: const [0.0, 0.60, 1.0],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.92),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: bubbleTint.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Primary specular highlight shine
          Positioned(
            top: size * 0.14,
            left: size * 0.17,
            child: Container(
              width: size * 0.28,
              height: size * 0.18,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.all(Radius.elliptical(size * 0.28, size * 0.18)),
              ),
            ),
          ),
          // Secondary subtle edge reflection
          Positioned(
            bottom: size * 0.14,
            right: size * 0.18,
            child: Container(
              width: size * 0.16,
              height: size * 0.10,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.60),
                borderRadius: BorderRadius.all(Radius.elliptical(size * 0.16, size * 0.10)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Emblem, brand wordmark, headline and subtitle.
class AuthHeader extends StatelessWidget {
  final String title;
  final String? subtitle;

  const AuthHeader({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 74,
          height: 74,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: AppTheme.midnightNavy.withValues(alpha: 0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: AppTheme.deepTeal.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.all(12),
          child: const Center(child: MedTechEmblem(size: 48)),
        ),
        const SizedBox(height: 12),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'MED ',
                style: GoogleFonts.manrope(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.midnightNavy,
                  letterSpacing: 3,
                ),
              ),
              TextSpan(
                text: 'TECH',
                style: GoogleFonts.manrope(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.deepTeal,
                  letterSpacing: 3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: AppTheme.midnightNavy,
            letterSpacing: -0.4,
          ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppTheme.mutedSlate,
            ),
          ),
        ],
      ],
    );
  }
}

/// White rounded surface that holds a form.
class AuthCard extends StatelessWidget {
  final Widget child;

  const AuthCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppTheme.midnightNavy.withValues(alpha: 0.07),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: AppTheme.deepTeal.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Labelled text field with the app's rounded input style.
class AuthField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final String? hint;
  final bool obscure;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final ValueChanged<String>? onFieldSubmitted;
  final String? Function(String?)? validator;
  final Widget? trailingLabel;

  const AuthField({
    super.key,
    required this.label,
    required this.controller,
    required this.icon,
    this.hint,
    this.obscure = false,
    this.suffix,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.focusNode,
    this.inputFormatters,
    this.maxLength,
    this.onFieldSubmitted,
    this.validator,
    this.trailingLabel,
  });

  OutlineInputBorder _border(Color color, [double width = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.midnightNavy,
              ),
            ),
            if (trailingLabel != null) trailingLabel!,
          ],
        ),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          obscureText: obscure,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          buildCounter: maxLength != null
              ? (context, {required currentLength, required isFocused, maxLength}) => null
              : null,
          onFieldSubmitted: onFieldSubmitted,
          validator: validator,
          style: GoogleFonts.manrope(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: AppTheme.midnightNavy,
          ),
          decoration: InputDecoration(
            counterText: '',
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            hintText: hint,
            hintStyle: GoogleFonts.manrope(fontSize: 13, color: AppTheme.lightSlate),
            prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 46),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 14, right: 8),
              child: Icon(icon, size: 20, color: AppTheme.deepTeal),
            ),
            suffixIcon: suffix,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: _border(const Color(0xFFE2E8F0), 1.2),
            enabledBorder: _border(const Color(0xFFE2E8F0), 1.2),
            focusedBorder: _border(AppTheme.deepTeal, 1.8),
            errorBorder: _border(AppTheme.statusDanger, 1.2),
            focusedErrorBorder: _border(AppTheme.statusDanger, 1.8),
          ),
        ),
      ],
    );
  }
}

/// Full-width gradient action button with a loading state.
class AuthPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  const AuthPrimaryButton({super.key, required this.label, required this.onPressed, this.loading = false});

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Opacity(
      opacity: enabled || loading ? 1 : 0.6,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.midnightNavy, AppTheme.deepTeal],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppTheme.deepTeal.withValues(alpha: 0.32),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: enabled ? onPressed : null,
            child: Center(
              child: loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: GoogleFonts.manrope(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Inline error banner for failed submissions.
class AuthErrorBanner extends StatelessWidget {
  final String message;

  const AuthErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.statusDangerLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.statusDanger.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, size: 18, color: AppTheme.statusDanger),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.manrope(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.statusDanger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Two-option switch used on the registration screen to choose the account type.
class AccountTypeSwitch extends StatelessWidget {
  final UserRole value;
  final ValueChanged<UserRole> onChanged;

  const AccountTypeSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF5F5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _option(UserRole.buyer, 'Hospital / Buyer', Icons.local_hospital_rounded),
          _option(UserRole.vendor, 'Vendor / Supplier', Icons.storefront_rounded),
        ],
      ),
    );
  }

  Widget _option(UserRole role, String label, IconData icon) {
    final selected = value == role;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(role),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: selected
                ? [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2))]
                : const [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: selected ? AppTheme.careTeal : AppTheme.mutedSlate),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 12.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? AppTheme.careTeal : AppTheme.mutedSlate,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Labelled dropdown that matches [AuthField].
class AuthDropdown extends StatelessWidget {
  final String label;
  final String value;
  final List<String> options;
  final IconData icon;
  final ValueChanged<String> onChanged;

  const AuthDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.icon,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppTheme.borderGrey),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.inkTeal),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.mutedSlate),
          style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.inkTeal),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            prefixIcon: Icon(icon, size: 20, color: AppTheme.careTeal),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            border: border,
            enabledBorder: border,
            focusedBorder: border.copyWith(borderSide: const BorderSide(color: AppTheme.careTeal, width: 2)),
          ),
          items: [for (final o in options) DropdownMenuItem(value: o, child: Text(o))],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ],
    );
  }
}