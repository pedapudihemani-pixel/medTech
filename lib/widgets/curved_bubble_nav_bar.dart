import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class CurvedBubbleNavBarItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int badgeCount;

  const CurvedBubbleNavBarItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.badgeCount = 0,
  });
}

/// Floating curved bottom navigation bar with an animated raised bubble
/// and curved wave/hill matching the user's reference design.
class CurvedBubbleNavBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<CurvedBubbleNavBarItem> items;
  final Color activeColor;
  final Color inactiveColor;
  final Color backgroundColor;

  const CurvedBubbleNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.activeColor = AppTheme.careTeal,
    this.inactiveColor = AppTheme.mutedSlate,
    this.backgroundColor = Colors.white,
  });

  @override
  State<CurvedBubbleNavBar> createState() => _CurvedBubbleNavBarState();
}

class _CurvedBubbleNavBarState extends State<CurvedBubbleNavBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _animPosition;
  double _currentFraction = 0.0;

  @override
  void initState() {
    super.initState();
    _currentFraction = widget.currentIndex.toDouble();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _animPosition = Tween<double>(
      begin: _currentFraction,
      end: _currentFraction,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));
  }

  @override
  void didUpdateWidget(covariant CurvedBubbleNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _animPosition = Tween<double>(
        begin: _currentFraction,
        end: widget.currentIndex.toDouble(),
      ).animate(CurvedAnimation(
        parent: _animController,
        curve: Curves.easeOutCubic,
      ));
      _animController.forward(from: 0.0).then((_) {
        _currentFraction = widget.currentIndex.toDouble();
      });
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.items.length;
    if (count == 0) return const SizedBox.shrink();

    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final barWidth = constraints.maxWidth;
          const barHeight = 84.0;
          const topOffset = 18.0;
          final tabWidth = barWidth / count;

          return SizedBox(
            width: barWidth,
            height: barHeight,
            child: AnimatedBuilder(
              animation: _animController,
              builder: (context, _) {
                final animVal = _animController.isAnimating
                    ? _animPosition.value
                    : widget.currentIndex.toDouble();
                final cx = (animVal + 0.5) * tabWidth;
                final activeItem = widget.items[widget.currentIndex];

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // 1. Curved Background with Wave/Hill
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _CurvedNavPainter(
                          cx: cx,
                          topOffset: topOffset,
                          backgroundColor: widget.backgroundColor,
                        ),
                      ),
                    ),

                    // 2. Inactive Tab Buttons
                    Positioned.fill(
                      top: topOffset,
                      child: Row(
                        children: List.generate(count, (index) {
                          final item = widget.items[index];
                          final isActive = index == widget.currentIndex;

                          return Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => widget.onTap(index),
                              child: Container(
                                alignment: Alignment.center,
                                padding: const EdgeInsets.only(top: 8),
                                child: Opacity(
                                  // Fade out inactive icon where the bubble rests
                                  opacity: isActive ? 0.0 : 1.0,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // Icon with optional badge
                                      item.badgeCount > 0
                                          ? Badge(
                                              label: Text(
                                                '${item.badgeCount}',
                                                style: const TextStyle(fontSize: 10),
                                              ),
                                              backgroundColor: widget.activeColor,
                                              child: Icon(
                                                item.icon,
                                                color: widget.inactiveColor,
                                                size: 22,
                                              ),
                                            )
                                          : Icon(
                                              item.icon,
                                              color: widget.inactiveColor,
                                              size: 22,
                                            ),
                                      const SizedBox(height: 3),
                                      Text(
                                        item.label,
                                        style: GoogleFonts.manrope(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: widget.inactiveColor,
                                          letterSpacing: -0.2,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),

                    // 3. Floating Raised Circular Bubble at animated position cx
                    Positioned(
                      left: cx - 26,
                      top: 0,
                      child: GestureDetector(
                        onTap: () => widget.onTap(widget.currentIndex),
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(
                              color: widget.activeColor.withValues(alpha: 0.25),
                              width: 2.0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: widget.activeColor.withValues(alpha: 0.28),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Icon(
                              activeItem.activeIcon,
                              color: widget.activeColor,
                              size: 25,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // 4. Active Tab Label under the floating bubble
                    Positioned(
                      left: cx - (tabWidth / 2),
                      width: tabWidth,
                      top: 56,
                      child: Text(
                        activeItem.label,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.manrope(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: widget.activeColor,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// Custom painter for the curved wave/hill bottom navigation bar.
class _CurvedNavPainter extends CustomPainter {
  final double cx;
  final double topOffset;
  final Color backgroundColor;

  _CurvedNavPainter({
    required this.cx,
    required this.topOffset,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Dimensions of the upward hill curve
    const hillRadius = 40.0;
    const hillPeakHalfWidth = 24.0;
    final hillPeakY = topOffset - 14.0; // rises 14px above flat baseline

    final path = Path();
    // Start at top-left corner
    path.moveTo(0, topOffset);

    // Left flat edge until the hill start
    final leftHill = (cx - hillRadius).clamp(0.0, w);
    path.lineTo(leftHill, topOffset);

    // Smooth bezier curve UP to hill peak
    path.cubicTo(
      cx - hillRadius * 0.55,
      topOffset,
      cx - hillPeakHalfWidth,
      hillPeakY,
      cx,
      hillPeakY,
    );

    // Smooth bezier curve DOWN from hill peak
    final rightHill = (cx + hillRadius).clamp(0.0, w);
    path.cubicTo(
      cx + hillPeakHalfWidth,
      hillPeakY,
      cx + hillRadius * 0.55,
      topOffset,
      rightHill,
      topOffset,
    );

    // Right flat edge to top-right
    path.lineTo(w, topOffset);

    // Right edge down to bottom
    path.lineTo(w, h);

    // Bottom edge to bottom-left
    path.lineTo(0, h);

    // Close path
    path.close();

    // 1. Soft top shadow
    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.08), 12.0, false);

    // 2. White fill
    final fillPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // 3. Subtle top outline border
    final borderPaint = Paint()
      ..color = AppTheme.careTealBorder.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final borderPath = Path()
      ..moveTo(0, topOffset)
      ..lineTo(leftHill, topOffset)
      ..cubicTo(
        cx - hillRadius * 0.55,
        topOffset,
        cx - hillPeakHalfWidth,
        hillPeakY,
        cx,
        hillPeakY,
      )
      ..cubicTo(
        cx + hillPeakHalfWidth,
        hillPeakY,
        cx + hillRadius * 0.55,
        topOffset,
        rightHill,
        topOffset,
      )
      ..lineTo(w, topOffset);

    canvas.drawPath(borderPath, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _CurvedNavPainter oldDelegate) {
    return oldDelegate.cx != cx ||
        oldDelegate.topOffset != topOffset ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}

