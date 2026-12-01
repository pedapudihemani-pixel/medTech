import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/med_tech_logo.dart';

/// Three-step MED TECH onboarding.
///
/// Layout: soft teal backdrop, brand tile + two-tone headline on the left,
/// a cut-out hero illustration that floats on the right, three floating icon
/// chips, and a rounded white panel with feature highlights, page indicator
/// and the primary action. Pages auto-advance every 2 seconds until the user
/// interacts or the last page is reached.
class OnboardingScreen extends StatefulWidget {
  final VoidCallback onFinish;

  const OnboardingScreen({super.key, required this.onFinish});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with TickerProviderStateMixin {
  static const Duration _autoScrollEvery = Duration(seconds: 2);

  static const List<_OnboardingPage> _pages = [
    _OnboardingPage(
      titleTop: 'Discover Medical',
      titleBottom: 'Equipment',
      subtitle: 'Imaging, surgical & diagnostic gear from trusted OEMs.',
      image: 'assets/images/onboarding_doctor.png',
      imageAlignment: Alignment.bottomRight,
      heroWidth: 0.96,
      heroHeight: 0.60,
      heroOverlap: 40,
      heroShiftX: 26,
      chipX: [0.26, 0.09, 0.03],
      chips: [Icons.health_and_safety_rounded, Icons.biotech_rounded, Icons.medication_rounded],
      features: [
        _Feature(Icons.storefront_rounded, 'Source Top\nSuppliers'),
        _Feature(Icons.verified_user_rounded, 'Trusted &\nVerified'),
        _Feature(Icons.bolt_rounded, 'Fast &\nConvenient'),
      ],
    ),
    _OnboardingPage(
      titleTop: 'Share Procurement',
      titleBottom: 'Requirements',
      subtitle: 'Post needs and compare quotes from verified vendors.',
      image: 'assets/images/onboarding_supplies.png',
      imageAlignment: Alignment(0.7, 1),
      heroWidth: 0.80,
      heroHeight: 0.52,
      heroOverlap: 4,
      heroShiftX: 18,
      chipX: [0.05, 0.02, 0.05],
      chips: [Icons.request_quote_rounded, Icons.compare_arrows_rounded, Icons.local_shipping_rounded],
      features: [
        _Feature(Icons.assignment_turned_in_rounded, 'Instant\nRFQs'),
        _Feature(Icons.compare_arrows_rounded, 'Compare\nQuotes'),
        _Feature(Icons.ac_unit_rounded, 'Cold-Chain\nDelivery'),
      ],
    ),
    _OnboardingPage(
      titleTop: 'Connect Buyers',
      titleBottom: 'and Vendors',
      subtitle: 'Negotiate, order and track on one secure B2B platform.',
      image: 'assets/images/onboarding_tracking.png',
      imageAlignment: Alignment(0.7, 1),
      heroWidth: 0.80,
      heroHeight: 0.54,
      heroOverlap: 4,
      heroShiftX: 18,
      chipX: [0.05, 0.02, 0.05],
      chips: [Icons.forum_rounded, Icons.receipt_long_rounded, Icons.notifications_active_rounded],
      features: [
        _Feature(Icons.handshake_rounded, 'Direct\nNegotiation'),
        _Feature(Icons.receipt_long_rounded, 'Digital\nOrders'),
        _Feature(Icons.my_location_rounded, 'Live Order\nTracking'),
      ],
    ),
  ];

  final PageController _pageController = PageController();
  late final AnimationController _enter =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  late final AnimationController _float =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))..repeat(reverse: true);

  Timer? _autoScroll;
  int _index = 0;
  DateTime? _lastBackPressTime;

  bool get _isLast => _index == _pages.length - 1;

  @override
  void initState() {
    super.initState();
    _enter.forward();
    _autoScroll = Timer.periodic(_autoScrollEvery, (_) {
      if (_isLast) {
        _stopAutoScroll();
      } else {
        _goTo(_index + 1);
      }
    });
  }

  @override
  void dispose() {
    _autoScroll?.cancel();
    _enter.dispose();
    _float.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _stopAutoScroll() {
    _autoScroll?.cancel();
    _autoScroll = null;
  }

  void _goTo(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeInOutCubic,
    );
  }

  void _onPageChanged(int page) {
    setState(() => _index = page);
    _enter.forward(from: 0);
  }

  void _next() {
    if (_isLast) {
      widget.onFinish();
    } else {
      _stopAutoScroll();
      _goTo(_index + 1);
    }
  }

  static double _seg(double t, double begin, double end, [Curve curve = Curves.easeOutCubic]) =>
      curve.transform(((t - begin) / (end - begin)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;

        // Step back through onboarding slides if beyond page 0
        if (_index > 0) {
          _stopAutoScroll();
          _pageController.previousPage(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeInOut,
          );
          return;
        }

        // On root onboarding page, require double back to exit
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
          value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFE3F6F5), Color(0xFFF1FBFA), Colors.white],
                stops: [0, 0.55, 1],
              ),
            ),
            child: Column(
              children: [
                Expanded(child: _buildStage()),
                _buildPanel(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ───────────────────────── Stage (hero + copy) ─────────────────────────

  Widget _buildStage() {
    final topInset = MediaQuery.of(context).padding.top;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            // Soft backdrop circles
            Positioned(
              top: -h * 0.18,
              right: -w * 0.30,
              child: _GlowCircle(size: w * 0.95, alpha: 0.13),
            ),
            Positioned(
              bottom: h * 0.02,
              right: -w * 0.22,
              child: _GlowCircle(size: w * 0.85, alpha: 0.10),
            ),

            // Hero illustration (cross-fades / slides between pages)
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 700),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                layoutBuilder: (current, previous) => Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomRight,
                  children: [...previous, if (current != null) current],
                ),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0.16, 0), end: Offset.zero).animate(animation),
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.9, end: 1).animate(animation),
                      alignment: Alignment.bottomRight,
                      child: child,
                    ),
                  ),
                ),
                child: _HeroImage(
                  key: ValueKey(_index),
                  page: _pages[_index],
                  float: _float,
                ),
              ),
            ),

            // Copy + floating chips (swipeable)
            Positioned.fill(
              child: NotificationListener<UserScrollNotification>(
                onNotification: (n) {
                  if (n.direction != ScrollDirection.idle) _stopAutoScroll();
                  return false;
                },
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, i) => _buildPage(i, w, h, topInset),
                ),
              ),
            ),

            // Skip
            Positioned(
              top: topInset + 8,
              right: 14,
              child: TextButton(
                onPressed: widget.onFinish,
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.mutedSlate,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
                child: Text(
                  'Skip',
                  style: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPage(int i, double w, double h, double topInset) {
    final page = _pages[i];
    final compact = h < 470;
    final titleSize = (w * 0.088).clamp(26.0, 38.0);

    return AnimatedBuilder(
      animation: Listenable.merge([_pageController, _enter, _float]),
      builder: (context, _) {
        final position = (_pageController.hasClients && _pageController.position.haveDimensions)
            ? (_pageController.page ?? _index.toDouble())
            : _index.toDouble();
        final delta = i - position;
        final t = i == _index ? _enter.value : 1.0;

        final logo = _seg(t, 0.0, 0.40, Curves.easeOutBack);
        final line1 = _seg(t, 0.08, 0.50);
        final line2 = _seg(t, 0.18, 0.60);
        final sub = _seg(t, 0.32, 0.72);
        final bar = _seg(t, 0.46, 0.86);

        Widget rise(double v, Widget child) => Opacity(
              opacity: v.clamp(0.0, 1.0),
              child: Transform.translate(offset: Offset(0, 24 * (1 - v)), child: child),
            );

        return Opacity(
          opacity: (1 - delta.abs() * 1.25).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(delta * 48, 0),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(24, topInset + (compact ? 44 : 58), 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Transform.scale(
                        scale: logo.clamp(0.0, 1.15),
                        alignment: Alignment.centerLeft,
                        child: Opacity(
                          opacity: logo.clamp(0.0, 1.0),
                          child: _BrandTile(size: compact ? 46 : 56),
                        ),
                      ),
                      SizedBox(height: compact ? 14 : 20),
                      rise(line1, _Headline(text: page.titleTop, size: titleSize, color: AppTheme.inkTeal)),
                      rise(line2, _Headline(text: page.titleBottom, size: titleSize, color: AppTheme.careTeal)),
                      const SizedBox(height: 10),
                      rise(
                        sub,
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: w * 0.62),
                          child: Text(
                            page.subtitle,
                            style: GoogleFonts.manrope(
                              fontSize: 14.5,
                              height: 1.45,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.mutedSlate,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: 72 * bar,
                        height: 4,
                        decoration: BoxDecoration(
                          gradient: AppTheme.brandGradient,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ),

                // Floating chips – staircase descending to the left
                _chip(page.chips[0], left: w * page.chipX[0], bottom: h * 0.30, appear: _seg(t, 0.30, 0.70, Curves.easeOutBack), phase: 0.0),
                _chip(page.chips[1], left: w * page.chipX[1], bottom: h * 0.20, appear: _seg(t, 0.40, 0.80, Curves.easeOutBack), phase: 0.33),
                _chip(page.chips[2], left: w * page.chipX[2], bottom: h * 0.07, appear: _seg(t, 0.50, 0.90, Curves.easeOutBack), phase: 0.66),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _chip(IconData icon, {required double left, required double bottom, required double appear, required double phase}) {
    final bob = math.sin((_float.value + phase) * math.pi * 2) * 5;
    return Positioned(
      left: left,
      bottom: bottom + bob,
      child: Transform.scale(
        scale: appear.clamp(0.0, 1.2),
        child: Opacity(opacity: appear.clamp(0.0, 1.0), child: _FloatingChip(icon: icon)),
      ),
    );
  }

  // ───────────────────────── Bottom panel ─────────────────────────

  Widget _buildPanel() {
    final page = _pages[_index];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(34)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.careTeal.withValues(alpha: 0.14),
            blurRadius: 34,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 84,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 380),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(begin: const Offset(0, 0.18), end: Offset.zero).animate(animation),
                      child: child,
                    ),
                  ),
                  child: _FeatureRow(key: ValueKey(_index), features: page.features),
                ),
              ),
              const SizedBox(height: 14),
              _PageDots(count: _pages.length, index: _index),
              const SizedBox(height: 20),
              _PrimaryButton(label: _isLast ? 'Get Started' : 'Next', onPressed: _next),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Data ─────────────────────────

class _OnboardingPage {
  final String titleTop;
  final String titleBottom;
  final String subtitle;
  final String image;
  final Alignment imageAlignment;
  final double heroWidth;
  final double heroHeight;
  final double heroOverlap;
  final double heroShiftX;
  final List<double> chipX;
  final List<IconData> chips;
  final List<_Feature> features;

  const _OnboardingPage({
    required this.titleTop,
    required this.titleBottom,
    required this.subtitle,
    required this.image,
    required this.imageAlignment,
    required this.heroWidth,
    required this.heroHeight,
    required this.heroOverlap,
    this.heroShiftX = 0,
    required this.chipX,
    required this.chips,
    required this.features,
  });
}

class _Feature {
  final IconData icon;
  final String label;

  const _Feature(this.icon, this.label);
}

// ───────────────────────── Widgets ─────────────────────────

class _GlowCircle extends StatelessWidget {
  final double size;
  final double alpha;

  const _GlowCircle({required this.size, required this.alpha});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [AppTheme.careTeal.withValues(alpha: alpha), AppTheme.careTeal.withValues(alpha: 0.02)],
        ),
      ),
    );
  }
}

class _HeroImage extends StatelessWidget {
  final _OnboardingPage page;
  final Animation<double> float;

  const _HeroImage({super.key, required this.page, required this.float});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final box = SizedBox(
          width: constraints.maxWidth * page.heroWidth,
          height: constraints.maxHeight * page.heroHeight,
          child: Image.asset(
            page.image,
            fit: BoxFit.contain,
            alignment: page.imageAlignment,
            filterQuality: FilterQuality.medium,
          ),
        );

        return Align(
          alignment: Alignment.bottomRight,
          child: Transform.translate(
            offset: Offset(page.heroShiftX, page.heroOverlap),
            child: AnimatedBuilder(
              animation: float,
              child: box,
              builder: (context, child) {
                final v = Curves.easeInOut.transform(float.value);
                return Transform.translate(
                  offset: Offset(0, -9 * v),
                  child: Transform.scale(
                    scale: 1 + 0.018 * v,
                    alignment: Alignment.bottomRight,
                    child: child,
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _BrandTile extends StatelessWidget {
  final double size;

  const _BrandTile({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: [
          BoxShadow(
            color: AppTheme.careTeal.withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Center(child: MedTechEmblem(size: size * 0.66)),
    );
  }
}

class _Headline extends StatelessWidget {
  final String text;
  final double size;
  final Color color;

  const _Headline({required this.text, required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        maxLines: 1,
        style: GoogleFonts.manrope(
          fontSize: size,
          fontWeight: FontWeight.w800,
          height: 1.18,
          letterSpacing: -0.6,
          color: color,
        ),
      ),
    );
  }
}

class _FloatingChip extends StatelessWidget {
  final IconData icon;

  const _FloatingChip({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppTheme.careTeal.withValues(alpha: 0.20),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Icon(icon, size: 26, color: AppTheme.careTeal),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final List<_Feature> features;

  const _FeatureRow({super.key, required this.features});

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < features.length; i++) {
      if (i > 0) {
        children.add(Container(width: 1, margin: const EdgeInsets.symmetric(vertical: 6), color: AppTheme.careTealBorder.withValues(alpha: 0.6)));
      }
      children.add(Expanded(child: _FeatureTile(feature: features[i])));
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }
}

class _FeatureTile extends StatelessWidget {
  final _Feature feature;

  const _FeatureTile({required this.feature});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(feature.icon, size: 28, color: AppTheme.careTeal),
        const SizedBox(height: 8),
        Text(
          feature.label,
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            fontSize: 12.5,
            height: 1.25,
            fontWeight: FontWeight.w700,
            color: AppTheme.inkTeal,
          ),
        ),
      ],
    );
  }
}

class _PageDots extends StatelessWidget {
  final int count;
  final int index;

  const _PageDots({required this.count, required this.index});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 30 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active ? AppTheme.careTeal : AppTheme.careTealBorder.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _PrimaryButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppTheme.brandGradient,
        borderRadius: BorderRadius.circular(29),
        boxShadow: [
          BoxShadow(
            color: AppTheme.careTeal.withValues(alpha: 0.38),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(29),
          onTap: onPressed,
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Row(
                key: ValueKey(label),
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.manrope(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
