import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'onboarding_screen.dart';

// Brand colors (Midnight Navy, Deep Teal, Amber Gold)
const Color _teal = Color(0xFF078F91);
const Color _navy = Color(0xFF102746);
const Color _orange = Color(0xFFE99A27);

/// Animated MED TECH Splash Screen written entirely in Flutter code:
/// - Uses verified assets from `assets/images/` (`med-tech-logo-transparent.png`, `med-tech-logo.jpeg`).
/// - Recreates the animated splash video natively with zero video player dependencies.
/// - Spring entrance of Medical Cross & Orange Orbital Swoosh.
/// - Medical kit supplies (syringe, capsule, vial, heart) bouncing into the shopping cart.
/// - Stacked "MED TECH" typography with animated Heartbeat ECG pulse wave cutting through 'D'.
/// - "EQUIP • CARE • HEAL" slogan with golden bullets.
/// - "── Your One-Stop Medical E-Commerce Platform ──" tagline.
/// - Smooth gradient bottom progress bar.
class SplashScreen extends StatefulWidget {
  final VoidCallback? onFinish;

  const SplashScreen({super.key, this.onFinish});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    // Total animation timeline: 3.5 seconds
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    );

    // Continuous floating/sparkle animation for background
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);

    _controller.forward().whenComplete(() {
      _navigateNext();
    });
  }

  void _navigateNext() {
    if (!mounted) return;
    if (widget.onFinish != null) {
      widget.onFinish!();
    } else {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (context, animation, secondaryAnimation) => OnboardingScreen(onFinish: () {}),
          transitionsBuilder: (context, a, secondaryAnimation, child) => FadeTransition(opacity: a, child: child),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _floatController.dispose();
    super.dispose();
  }

  static double _clamp(double x) => x < 0.0 ? 0.0 : (x > 1.0 ? 1.0 : x);
  static double _phase(double t, double start, double duration) => _clamp((t - start) / duration);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FCFD),
      body: AnimatedBuilder(
        animation: Listenable.merge([_controller, _floatController]),
        builder: (context, _) {
          final t = _controller.value * 3.5; // t in seconds (0.0 to 3.5)
          final floatVal = _floatController.value;

          // Animation timings
          // 1. Emblem Scale (0.1s -> 0.9s, spring easeOutBack)
          final emblemProgress = _phase(t, 0.1, 0.8);
          final emblemScale = Curves.easeOutBack.transform(emblemProgress);
          final emblemOpacity = Curves.easeIn.transform(_phase(t, 0.1, 0.4));

          // 2. 3 Medical items (Capsule, Tablet, Bottle) dropping from top into cart
          // Item 1: Two-tone Capsule Pill (0.70s -> 1.30s)
          final item1Progress = Curves.bounceOut.transform(_phase(t, 0.70, 0.60));
          final item1Opacity = _phase(t, 0.70, 0.15);
          final item1Top = -125.0 + (36.0 - (-125.0)) * item1Progress;

          // Item 2: Scored Round Tablet (0.88s -> 1.48s)
          final item2Progress = Curves.bounceOut.transform(_phase(t, 0.88, 0.60));
          final item2Opacity = _phase(t, 0.88, 0.15);
          final item2Top = -155.0 + (32.0 - (-155.0)) * item2Progress;

          // Item 3: Medicine Bottle / Syrup Vial (1.05s -> 1.65s)
          final item3Progress = Curves.bounceOut.transform(_phase(t, 1.05, 0.60));
          final item3Opacity = _phase(t, 1.05, 0.15);
          final item3Top = -135.0 + (36.0 - (-135.0)) * item3Progress;

          // Heart accent pop when items land in cart
          final heartProgress = Curves.easeOutBack.transform(_phase(t, 1.35, 0.40));
          final heartOpacity = _phase(t, 1.35, 0.25);

          // 3. Brand Text "MED TECH" entrance (1.3s -> 2.1s)
          final textProgress = Curves.easeOutCubic.transform(_phase(t, 1.3, 0.8));
          final textOpacity = _phase(t, 1.3, 0.5);
          final textSlide = (1.0 - textProgress) * 20.0;

          // 4. Heartbeat ECG pulse wave drawing across 'D' (1.6s -> 2.5s)
          final ecgProgress = Curves.easeInOut.transform(_phase(t, 1.6, 0.9));

          // 5. Slogan "EQUIP • CARE • HEAL" (1.9s -> 2.6s)
          final sloganOpacity = Curves.easeOut.transform(_phase(t, 1.9, 0.7));

          // 6. Subtitle Tagline (2.2s -> 2.9s)
          final taglineOpacity = Curves.easeOut.transform(_phase(t, 2.2, 0.7));

          // 7. Bottom Progress bar fill (0.6s -> 3.2s)
          final barProgress = Curves.easeInOut.transform(_phase(t, 0.6, 2.6));
          final barOpacity = _phase(t, 0.5, 0.4);

          // Exit fade (3.3s -> 3.5s)
          final exitOpacity = 1.0 - Curves.easeIn.transform(_phase(t, 3.3, 0.2));

          return Opacity(
            opacity: exitOpacity,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFF8FCFD),
                    Color(0xFFEDF8F9),
                    Color(0xFFF3F9FA),
                  ],
                ),
              ),
              child: SafeArea(
                child: Stack(
                  children: [
                    // Subtle Floating Medical Plus / Sparkle Particles in background
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _BackgroundFloatingCrossesPainter(floatOffset: floatVal),
                      ),
                    ),

                    // Central Soft Radial Glow
                    Center(
                      child: Container(
                        width: 380,
                        height: 380,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            radius: 0.5,
                            colors: [
                              _teal.withValues(alpha: 0.12),
                              _teal.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Centered Brand Content
                    Center(
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // 1. Central Medical Cross Emblem with Orange Orbital Swoosh & Cart Items
                              SizedBox(
                                width: 180,
                                height: 160,
                                child: Stack(
                                  alignment: Alignment.center,
                                  clipBehavior: Clip.none,
                                  children: [
                                    // Cross Emblem with Orange Orbital Swoosh
                                    Transform.scale(
                                      scale: emblemScale,
                                      child: Opacity(
                                        opacity: emblemOpacity,
                                        child: Image.asset(
                                          'assets/images/med-tech-logo-transparent.png',
                                          width: 160,
                                          height: 160,
                                          fit: BoxFit.contain,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Image.asset(
                                              'assets/images/med-tech-logo.jpeg',
                                              width: 160,
                                              height: 160,
                                              fit: BoxFit.contain,
                                            );
                                          },
                                        ),
                                      ),
                                    ),

                                    // 3 Medical Items (Capsule, Tablet, Bottle) dropping from top into the cart
                                    if (item1Opacity > 0)
                                      Positioned(
                                        left: 56,
                                        top: item1Top,
                                        child: Opacity(
                                          opacity: item1Opacity,
                                          child: Transform.rotate(
                                            angle: -0.28 * item1Progress,
                                            child: _buildCapsuleIcon(),
                                          ),
                                        ),
                                      ),

                                    if (item2Opacity > 0)
                                      Positioned(
                                        left: 81,
                                        top: item2Top,
                                        child: Opacity(
                                          opacity: item2Opacity,
                                          child: Transform.rotate(
                                            angle: 0.10 * item2Progress,
                                            child: _buildTabletIcon(),
                                          ),
                                        ),
                                      ),

                                    if (item3Opacity > 0)
                                      Positioned(
                                        left: 104,
                                        top: item3Top,
                                        child: Opacity(
                                          opacity: item3Opacity,
                                          child: Transform.rotate(
                                            angle: 0.22 * item3Progress,
                                            child: _buildMedicineBottleIcon(),
                                          ),
                                        ),
                                      ),

                                    // Heart accent pop when items land into cart
                                    if (heartOpacity > 0)
                                      Positioned(
                                        right: 48,
                                        top: 26,
                                        child: Opacity(
                                          opacity: heartOpacity,
                                          child: Transform.scale(
                                            scale: heartProgress,
                                            child: Container(
                                              padding: const EdgeInsets.all(3.5),
                                              decoration: const BoxDecoration(
                                                color: Color(0xFFFF5252),
                                                shape: BoxShape.circle,
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Color(0x40FF5252),
                                                    blurRadius: 4,
                                                    offset: Offset(0, 1.5),
                                                  ),
                                                ],
                                              ),
                                              child: const Icon(
                                                Icons.favorite_rounded,
                                                size: 8,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 18),

                              // 2. Stacked Brand Typography: MED (with pulse) over TECH
                              Transform.translate(
                                offset: Offset(0, textSlide),
                                child: Opacity(
                                  opacity: textOpacity,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Line 1: "MED" with Heartbeat ECG cutting across 'D'
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            'ME',
                                            style: GoogleFonts.outfit(
                                              fontSize: 44,
                                              fontWeight: FontWeight.w900,
                                              color: _navy,
                                              letterSpacing: 2.0,
                                              height: 1.0,
                                            ),
                                          ),
                                          _buildLetterDWithPulse(ecgProgress),
                                        ],
                                      ),

                                      // Line 2: "TECH" in vibrant Medical Teal
                                      Text(
                                        'TECH',
                                        style: GoogleFonts.outfit(
                                          fontSize: 44,
                                          fontWeight: FontWeight.w900,
                                          color: _teal,
                                          letterSpacing: 4.0,
                                          height: 1.05,
                                        ),
                                      ),

                                      const SizedBox(height: 12),

                                      // 3. Slogan: EQUIP • CARE • HEAL
                                      Opacity(
                                        opacity: sloganOpacity,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            _buildSloganWord('EQUIP'),
                                            _buildBullet(),
                                            _buildSloganWord('CARE'),
                                            _buildBullet(),
                                            _buildSloganWord('HEAL'),
                                          ],
                                        ),
                                      ),

                                      const SizedBox(height: 18),

                                      // 4. Tagline: ── Your One-Stop Medical E-Commerce Platform ──
                                      Opacity(
                                        opacity: taglineOpacity,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              width: 36,
                                              height: 1.2,
                                              color: const Color(0xFFCBD5E1),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 10),
                                              child: Text(
                                                'Your One-Stop Medical E-Commerce Platform',
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 10,
                                                  fontStyle: FontStyle.italic,
                                                  fontWeight: FontWeight.w500,
                                                  color: const Color(0xFF475569),
                                                  letterSpacing: 0.2,
                                                ),
                                              ),
                                            ),
                                            Container(
                                              width: 36,
                                              height: 1.2,
                                              color: const Color(0xFFCBD5E1),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // 5. Bottom Loading Progress Bar (exact match to video)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 48,
                      child: Opacity(
                        opacity: barOpacity,
                        child: Center(
                          child: Container(
                            width: 170,
                            height: 4.5,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE2F1F2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                width: 170 * barProgress,
                                height: 4.5,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [_navy, _teal, _orange],
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _teal.withValues(alpha: 0.35),
                                      blurRadius: 6,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Builds the 'D' letter with an animated heartbeat pulse line cutting across and extending right
  Widget _buildLetterDWithPulse(double ecgProgress) {
    return SizedBox(
      width: 48,
      height: 44,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          // The base letter 'D'
          Text(
            'D',
            style: GoogleFonts.outfit(
              fontSize: 44,
              fontWeight: FontWeight.w900,
              color: _navy,
              letterSpacing: 1.0,
              height: 1.0,
            ),
          ),

          // Animated ECG Pulse line cutting across the 'D'
          Positioned(
            left: 10,
            right: 0,
            top: 6,
            bottom: 6,
            child: CustomPaint(
              painter: _HeartbeatEcgPainter(
                progress: ecgProgress,
                color: _teal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCapsuleIcon() {
    return Container(
      width: 22,
      height: 12,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _orange, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _orange.withValues(alpha: 0.28),
            blurRadius: 4,
            offset: const Offset(0, 1.5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            decoration: const BoxDecoration(
              color: _orange,
              borderRadius: BorderRadius.horizontal(left: Radius.circular(5)),
            ),
          ),
          const Expanded(child: SizedBox()),
        ],
      ),
    );
  }

  Widget _buildTabletIcon() {
    return Container(
      width: 17,
      height: 17,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: _teal, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: _teal.withValues(alpha: 0.3),
            blurRadius: 4,
            offset: const Offset(0, 1.5),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 1.4,
          height: 11,
          decoration: BoxDecoration(
            color: _teal,
            borderRadius: BorderRadius.circular(0.7),
          ),
        ),
      ),
    );
  }

  Widget _buildMedicineBottleIcon() {
    return Container(
      width: 18,
      height: 24,
      decoration: BoxDecoration(
        color: const Color(0xFFE0F2FE),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFF0284C7), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0284C7).withValues(alpha: 0.25),
            blurRadius: 4,
            offset: const Offset(0, 1.5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 10,
            height: 4,
            decoration: const BoxDecoration(
              color: Color(0xFF0284C7),
              borderRadius: BorderRadius.vertical(top: Radius.circular(2)),
            ),
          ),
          const Expanded(
            child: Center(
              child: Icon(Icons.water_drop_rounded, size: 9, color: Color(0xFF0284C7)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSloganWord(String word) {
    return Text(
      word,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 12.5,
        fontWeight: FontWeight.w800,
        color: const Color(0xFF1E3A5F),
        letterSpacing: 2.2,
      ),
    );
  }

  Widget _buildBullet() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Container(
        width: 4.5,
        height: 4.5,
        decoration: const BoxDecoration(
          color: _orange,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// Traces the animated Heartbeat ECG pulse wave across the 'D'
class _HeartbeatEcgPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _HeartbeatEcgPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;
    final mid = h * 0.52;

    final path = Path();
    path.moveTo(0, mid);
    path.lineTo(w * 0.20, mid);
    path.lineTo(w * 0.32, mid - h * 0.40);
    path.lineTo(w * 0.46, mid + h * 0.45);
    path.lineTo(w * 0.60, mid - h * 0.55);
    path.lineTo(w * 0.72, mid + h * 0.20);
    path.lineTo(w * 0.82, mid);
    path.lineTo(w, mid);

    final pathMetrics = path.computeMetrics();
    for (final metric in pathMetrics) {
      final extractLength = metric.length * progress;
      final extracted = metric.extractPath(0.0, extractLength);
      canvas.drawPath(extracted, paint);

      if (progress < 1.0) {
        final tangent = metric.getTangentForOffset(extractLength);
        if (tangent != null) {
          final dotPaint = Paint()..color = const Color(0xFF00C2CB);
          canvas.drawCircle(tangent.position, 2.6, dotPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HeartbeatEcgPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

/// Subtle background medical plus and sparkle particles drifting gently
class _BackgroundFloatingCrossesPainter extends CustomPainter {
  final double floatOffset;

  const _BackgroundFloatingCrossesPainter({required this.floatOffset});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final points = [
      Offset(w * 0.12, h * 0.16),
      Offset(w * 0.88, h * 0.14),
      Offset(w * 0.08, h * 0.46),
      Offset(w * 0.92, h * 0.44),
      Offset(w * 0.16, h * 0.76),
      Offset(w * 0.84, h * 0.80),
      Offset(w * 0.50, h * 0.08),
      Offset(w * 0.32, h * 0.92),
    ];

    final paintCross = Paint()
      ..color = _teal.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      final dy = math.sin((floatOffset * 2 * math.pi) + (i * 0.8)) * 5.0;
      final center = Offset(p.dx, p.dy + dy);

      final arm = (i % 2 == 0) ? 5.5 : 4.0;
      canvas.drawLine(Offset(center.dx - arm, center.dy), Offset(center.dx + arm, center.dy), paintCross);
      canvas.drawLine(Offset(center.dx, center.dy - arm), Offset(center.dx, center.dy + arm), paintCross);
    }
  }

  @override
  bool shouldRepaint(covariant _BackgroundFloatingCrossesPainter oldDelegate) {
    return oldDelegate.floatOffset != floatOffset;
  }
}
