import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

enum FeedbackType { success, info, warning, error }

/// Unified, professional snackbar component for the MED TECH application.
/// Provides consistent styling across 4 feedback states:
/// - Success: Green (#059669) - operation completed successfully
/// - Error: Red (#DC2626) - operation failed or error occurred
/// - Warning: Orange/Amber (#D97706) - important warning
/// - Info: Blue/Teal (#0284C7) - informational update
class ProfessionalFeedback {
  static void show(
    BuildContext context, {
    required String title,
    String? message,
    FeedbackType type = FeedbackType.info,
    Duration duration = const Duration(seconds: 3),
    VoidCallback? onAction,
    String? actionLabel,
  }) {
    Color accentColor;
    Color bgPill;
    IconData icon;

    switch (type) {
      case FeedbackType.success:
        accentColor = const Color(0xFF10B981);
        bgPill = const Color(0xFF059669);
        icon = Icons.check_circle_rounded;
        break;
      case FeedbackType.warning:
        accentColor = const Color(0xFFFBBF24);
        bgPill = const Color(0xFFD97706);
        icon = Icons.warning_amber_rounded;
        break;
      case FeedbackType.error:
        accentColor = const Color(0xFFF87171);
        bgPill = const Color(0xFFDC2626);
        icon = Icons.error_outline_rounded;
        break;
      case FeedbackType.info:
        accentColor = const Color(0xFF38BDF8);
        bgPill = const Color(0xFF0284C7);
        icon = Icons.info_outline_rounded;
        break;
    }

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: Colors.transparent,
        duration: duration,
        margin: const EdgeInsets.only(bottom: 24, left: 16, right: 16),
        padding: EdgeInsets.zero,
        content: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.midnightNavy,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: accentColor.withValues(alpha: 0.5), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                  BoxShadow(
                    color: bgPill.withValues(alpha: 0.20),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: bgPill.withValues(alpha: 0.22),
                      shape: BoxShape.circle,
                      border: Border.all(color: accentColor.withValues(alpha: 0.4)),
                    ),
                    child: Icon(icon, color: accentColor, size: 19),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.manrope(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.2,
                          ),
                        ),
                        if (message != null && message.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            message,
                            style: GoogleFonts.manrope(
                              fontSize: 11,
                              color: const Color(0xFF94A3B8),
                              height: 1.25,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (actionLabel != null && onAction != null) ...[
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: onAction,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        backgroundColor: accentColor.withValues(alpha: 0.15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text(
                        actionLabel,
                        style: GoogleFonts.manrope(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: accentColor,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static void showSuccess(BuildContext context, {required String title, String? message, VoidCallback? onAction, String? actionLabel}) {
    show(context, title: title, message: message, type: FeedbackType.success, onAction: onAction, actionLabel: actionLabel);
  }

  static void showInfo(BuildContext context, {required String title, String? message}) {
    show(context, title: title, message: message, type: FeedbackType.info);
  }

  static void showWarning(BuildContext context, {required String title, String? message}) {
    show(context, title: title, message: message, type: FeedbackType.warning);
  }

  static void showError(BuildContext context, {required String title, String? message}) {
    show(context, title: title, message: message, type: FeedbackType.error);
  }
}
