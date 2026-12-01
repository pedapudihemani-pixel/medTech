import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

enum RoyalBadgeType { success, warning, danger, info, gold, neutral }

class RoyalBadge extends StatelessWidget {
  final String label;
  final IconData? icon;
  final RoyalBadgeType type;
  final bool hasPulsingDot;

  const RoyalBadge({
    super.key,
    required this.label,
    this.icon,
    this.type = RoyalBadgeType.neutral,
    this.hasPulsingDot = false,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    Color border;

    switch (type) {
      case RoyalBadgeType.success:
        bg = AppTheme.statusSuccessLight;
        fg = AppTheme.statusSuccess;
        border = const Color(0xFFA7F3D0);
        break;
      case RoyalBadgeType.warning:
        bg = AppTheme.statusWarningLight;
        fg = AppTheme.statusWarning;
        border = const Color(0xFFFDE68A);
        break;
      case RoyalBadgeType.danger:
        bg = AppTheme.statusDangerLight;
        fg = AppTheme.statusDanger;
        border = const Color(0xFFFECACA);
        break;
      case RoyalBadgeType.info:
        bg = AppTheme.statusInfoLight;
        fg = AppTheme.statusInfo;
        border = const Color(0xFFBAE6FD);
        break;
      case RoyalBadgeType.gold:
        bg = AppTheme.royalGoldLight;
        fg = const Color(0xFFB45309);
        border = AppTheme.royalGoldBorder;
        break;
      case RoyalBadgeType.neutral:
        bg = const Color(0xFFF1F5F9);
        fg = AppTheme.darkSlate;
        border = AppTheme.borderGrey;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasPulsingDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: fg,
              ),
            ),
            const SizedBox(width: 5),
          ] else if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: fg,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

