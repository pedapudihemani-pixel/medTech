import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

/// MED TECH brand lock-up: emblem + wordmark (+ optional tagline).
/// Supports rendering the official full brand logo asset (`assets/images/app-logo.png`)
/// or the emblem lock-up using (`assets/images/med-tech-logo.jpeg`).
class MedTechLogo extends StatelessWidget {
  final double height;
  final bool showTagline;
  final bool useFullLogoImage;
  final VoidCallback? onTap;

  const MedTechLogo({
    super.key,
    this.height = 44,
    this.showTagline = true,
    this.useFullLogoImage = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget logoWidget;

    if (useFullLogoImage) {
      logoWidget = Image.asset(
        'assets/images/app-logo.png',
        height: height,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => _fallbackLockup(),
      );
    } else {
      logoWidget = _fallbackLockup();
    }

    if (onTap == null) return logoWidget;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: logoWidget,
    );
  }

  Widget _fallbackLockup() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        MedTechEmblem(size: height * 0.88),
        const SizedBox(width: 10),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Med',
                    style: GoogleFonts.manrope(
                      fontSize: height * 0.44,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.inkTeal,
                      letterSpacing: -0.5,
                    ),
                  ),
                  TextSpan(
                    text: 'Tech',
                    style: GoogleFonts.manrope(
                      fontSize: height * 0.44,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.careTeal,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),
            if (showTagline)
              Padding(
                padding: const EdgeInsets.only(top: 1.0),
                child: Text(
                  'EQUIP • CARE • HEAL',
                  style: GoogleFonts.manrope(
                    fontSize: height * 0.17,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.careTeal,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// The MED TECH emblem (medical cross with procurement cart & swoosh).
/// Uses official asset `assets/images/med-tech-logo.jpeg` with CustomPaint fallback.
class MedTechEmblem extends StatelessWidget {
  final double size;
  final BorderRadius? borderRadius;

  const MedTechEmblem({super.key, this.size = 56, this.borderRadius});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(size * 0.22),
      child: Image.asset(
        'assets/images/med-tech-logo.jpeg',
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return SizedBox(
            width: size * 1.05,
            height: size,
            child: CustomPaint(painter: _MedTechEmblemPainter()),
          );
        },
      ),
    );
  }
}

class _MedTechEmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final crossLeft = w * 0.28;
    final crossTop = h * 0.12;
    final crossWidth = w * 0.68;
    final crossHeight = h * 0.76;

    // 1. Speed lines
    final speedPaint = Paint()
      ..color = AppTheme.careTeal
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = h * 0.055;
    canvas.drawLine(Offset(w * 0.08, h * 0.40), Offset(w * 0.26, h * 0.40), speedPaint);
    canvas.drawLine(Offset(w * 0.02, h * 0.50), Offset(w * 0.25, h * 0.50), speedPaint);
    canvas.drawLine(Offset(w * 0.07, h * 0.60), Offset(w * 0.27, h * 0.60), speedPaint);

    // 2. Rounded medical cross
    final arm = crossWidth * 0.34;
    final cx = crossLeft + crossWidth / 2;
    final cy = crossTop + crossHeight / 2;
    final r = crossWidth * 0.10;

    final crossPath = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: crossWidth, height: arm),
        Radius.circular(r),
      ))
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: arm, height: crossHeight),
        Radius.circular(r),
      ));

    final crossPaint = Paint()
      ..shader = const LinearGradient(
        colors: [AppTheme.careTealBright, AppTheme.careTeal, AppTheme.careTealDark],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(crossLeft, crossTop, crossWidth, crossHeight));
    canvas.drawPath(crossPath, crossPaint);

    // 3. Swoosh arc
    final swooshPaint = Paint()
      ..color = AppTheme.amberGold
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = h * 0.06;
    final swooshPath = Path()
      ..moveTo(cx * 0.95, cy * 0.95)
      ..cubicTo(
        cx + crossWidth * 0.35, cy * 0.6,
        cx + crossWidth * 0.40, crossTop - h * 0.08,
        cx * 0.85, crossTop - h * 0.04,
      );
    canvas.drawPath(swooshPath, swooshPaint);

    // 4. Cart
    final cartPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.055
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final cartW = arm * 0.65;
    final cartStartX = cx - cartW * 0.65;
    final cartStartY = cy - arm * 0.28;

    final cartPath = Path()
      ..moveTo(cartStartX, cartStartY)
      ..lineTo(cartStartX + cartW * 0.22, cartStartY)
      ..lineTo(cartStartX + cartW * 0.42, cartStartY + arm * 0.45)
      ..lineTo(cartStartX + cartW * 0.95, cartStartY + arm * 0.45)
      ..lineTo(cartStartX + cartW * 1.10, cartStartY + arm * 0.10)
      ..lineTo(cartStartX + cartW * 0.32, cartStartY + arm * 0.10);
    canvas.drawPath(cartPath, cartPaint);

    final wheelPaint = Paint()..color = Colors.white;
    final wheelRadius = h * 0.042;
    canvas.drawCircle(Offset(cartStartX + cartW * 0.46, cartStartY + arm * 0.62), wheelRadius, wheelPaint);
    canvas.drawCircle(Offset(cartStartX + cartW * 0.88, cartStartY + arm * 0.62), wheelRadius, wheelPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
