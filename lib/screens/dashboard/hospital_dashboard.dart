import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../bloc/marketplace/marketplace_bloc.dart';
import '../../bloc/marketplace/marketplace_event.dart';
import '../../models/user_model.dart';
import '../../models/product.dart';
import '../../models/category.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../models/dashboard_models.dart';
import '../../widgets/medical_image.dart';
import '../../widgets/med_tech_logo.dart';
import '../requirements/request_quote_sheet.dart';
import '../marketplace/product_details_sheet.dart';
import '../notifications/notifications_screen.dart';
import '../chat/chat_screen.dart';
import '../events/upcoming_events_screen.dart';

/// Redesigned Buyer / Hospital Home Screen matching the marketplace reference UI:
/// - Deep Navy Blue Header with Greeting, Hospital Name, Notification & Profile
/// - Prominent Embedded Search Field with Filter Icon
/// - Horizontally Scrollable Popular Category Chips
/// - Promotional Hero Healthcare Banner with Carousel Indicators
/// - 4 Marketplace Statistics Cards (Suppliers, Products, Hospitals, Orders)
/// - Browse by Category: 8 image cards with distinct, realistic medical imagery
/// - Trending Medical Products horizontal card carousel
/// - Top Verified Medical Suppliers with "View Profile" & "Contact Vendor"
/// - Latest Medical Products 2-column grid
/// - Upcoming Medical Events & Conferences
/// - Recent Hospital Procurement Enquiries
class HospitalDashboard extends StatefulWidget {
  final AppState appState;
  final Function(int) onNavigateToTab;

  const HospitalDashboard({
    super.key,
    required this.appState,
    required this.onNavigateToTab,
  });

  @override
  State<HospitalDashboard> createState() => _HospitalDashboardState();
}

class _DashboardBannerItem {
  final String title;
  final String? subtitle;
  final String buttonText;
  final VoidCallback onTap;
  final String imageUrl;
  final List<Color> gradientColors;
  final Color buttonColor;
  final Color buttonTextColor;

  const _DashboardBannerItem({
    required this.title,
    this.subtitle,
    required this.buttonText,
    required this.onTap,
    required this.imageUrl,
    required this.gradientColors,
    required this.buttonColor,
    required this.buttonTextColor,
  });

  factory _DashboardBannerItem.fromJson(
    Map<String, dynamic> json,
    Function(int) onNavigateToTab,
  ) {
    Color parseHex(String? hex, Color defaultColor) {
      if (hex == null) return defaultColor;
      final clean = hex.replaceAll('#', '');
      if (clean.length == 6) {
        return Color(int.parse('0xFF$clean'));
      }
      return defaultColor;
    }

    final target = json['targetTab']?.toString() ?? 'marketplace';
    final targetIndex = target == 'requirements' ? 2 : 1;

    final gradList = json['gradientColors'] as List<dynamic>?;
    final List<Color> gradients = gradList != null && gradList.isNotEmpty
        ? gradList.map((c) => parseHex(c.toString(), AppTheme.midnightNavy)).toList()
        : const [AppTheme.midnightNavy, AppTheme.deepTeal];

    return _DashboardBannerItem(
      title: json['title']?.toString() ?? 'Medical Equipment\nProcurement',
      subtitle: json['subtitle']?.toString(),
      buttonText: json['buttonText']?.toString() ?? 'Explore Now',
      onTap: () => onNavigateToTab(targetIndex),
      imageUrl: json['imageUrl']?.toString() ??
          'https://images.unsplash.com/photo-1622253692010-333f2da6031d?w=800',
      gradientColors: gradients,
      buttonColor: parseHex(json['buttonColor']?.toString(), AppTheme.amberGold),
      buttonTextColor: parseHex(json['buttonTextColor']?.toString(), AppTheme.midnightNavy),
    );
  }
}

class _HospitalDashboardState extends State<HospitalDashboard> {
  final TextEditingController _searchController = TextEditingController();
  late final PageController _bannerController;
  Timer? _bannerTimer;
  int _heroBannerIndex = 0;
  String _selectedCategoryChip = 'Popular';

  List<String> get _categoryChips {
    final names = widget.appState.categories.map((c) => c.name).toList();
    if (names.isNotEmpty) {
      return ['Popular', ...names];
    }
    return const ['Popular'];
  }

  List<_DashboardBannerItem> get _heroBanners {
    return widget.appState.banners
        .map((b) => _DashboardBannerItem.fromJson(b, widget.onNavigateToTab))
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _bannerController = PageController();
    _startBannerTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.appState.syncWithBackend();
    });
  }

  void _startBannerTimer() {
    _bannerTimer?.cancel();
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      if (_bannerController.hasClients && _heroBanners.length > 1) {
        final nextIndex = (_heroBannerIndex + 1) % _heroBanners.length;
        _bannerController.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 550),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _openProductDetails(MedicalProduct product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ProductDetailsSheet(
        product: product,
        appState: widget.appState,
      ),
    );
  }

  void _openRequestQuote(MedicalProduct product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RequestQuoteSheet(
        initialProduct: product,
        appState: widget.appState,
      ),
    );
  }

  void _contactSupplier(VerifiedSupplier supplier) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => B2BChatScreen(
          appState: widget.appState,
          recipientId: supplier.id,
          initialRecipientName: supplier.name,
          contextTitle: 'Supplier Inquiry: ${supplier.name}',
        ),
      ),
    );
  }

  void _openRequirementDetails(RecentEnquiry enquiry) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: enquiry.isUrgent ? AppTheme.statusDangerLight : enquiry.iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    enquiry.icon,
                    size: 22,
                    color: enquiry.isUrgent ? AppTheme.statusDanger : enquiry.iconColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        enquiry.title,
                        style: GoogleFonts.manrope(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.midnightNavy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        enquiry.hospitalName,
                        style: GoogleFonts.manrope(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.mutedSlate,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.borderGrey),
              ),
              child: Column(
                children: [
                  _enquiryDetailRow(Icons.inventory_2_outlined, 'Required Quantity', enquiry.quantity),
                  const Divider(height: 18, color: AppTheme.borderGrey),
                  _enquiryDetailRow(Icons.location_on_outlined, 'Location', enquiry.location),
                  const Divider(height: 18, color: AppTheme.borderGrey),
                  _enquiryDetailRow(Icons.local_offer_outlined, 'Quotation Status', enquiry.status),
                  const Divider(height: 18, color: AppTheme.borderGrey),
                  _enquiryDetailRow(Icons.schedule_rounded, 'Posted', enquiry.postedTime),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.midnightNavy,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  'Close',
                  style: GoogleFonts.manrope(fontSize: 13.5, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _enquiryDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.deepTeal),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.manrope(fontSize: 12, color: AppTheme.mutedSlate, fontWeight: FontWeight.w600),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.manrope(fontSize: 12.5, color: AppTheme.midnightNavy, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.appState.currentUser ??
        const AppUser(
          id: '',
          name: '',
          email: '',
          role: UserRole.buyer,
        );
    final categories = widget.appState.categories;
    final trendingProducts = widget.appState.products.take(5).toList();
    final latestProducts = widget.appState.products.reversed.take(4).toList();
    final suppliers = widget.appState.suppliers;
    final events = widget.appState.events;
    final enquiries = widget.appState.recentEnquiries.take(4).toList();

    return Scaffold(
      backgroundColor: AppTheme.lightBg,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Deep Navy Blue Institutional Header with Search & Chips
            _buildNavyHeader(user),

            // 2. Promotional Healthcare Hero Banner
            const SizedBox(height: 18),
            _buildHeroBanner(),

            // 3. Marketplace Statistics Cards (12,500+ Suppliers, 65,000+ Products)
            const SizedBox(height: 18),
            _buildMarketplaceStats(),

            // 4. Browse by Medical Categories (Image-Based Modern Grid)
            const SizedBox(height: 24),
            _buildCategoriesSection(categories),

            // 5. Trending Medical Products (Horizontal Carousel)
            const SizedBox(height: 26),
            _buildTrendingProducts(trendingProducts),

            // 6. Top Verified Medical Suppliers
            const SizedBox(height: 26),
            _buildTopSuppliers(suppliers),

            // 7. Latest Medical Products (2-Column Grid)
            const SizedBox(height: 26),
            _buildLatestProducts(latestProducts),

            // 8. Upcoming Medical Events & Conferences
            const SizedBox(height: 26),
            _buildUpcomingEvents(events),

            // 9. Recent Hospital Procurement Enquiries
            const SizedBox(height: 26),
            _buildRecentEnquiries(enquiries),

            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 1. SIGNATURE BRAND GRADIENT HEADER (Login Button Colors: Midnight Navy to Deep Teal)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildNavyHeader(AppUser user) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.midnightNavy, AppTheme.deepTeal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.deepTeal.withValues(alpha: 0.30),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        child: Stack(
          children: [
            // Elegant subtle bubble spheres in background
            Positioned(
              top: -30,
              right: -25,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 1.2),
                ),
              ),
            ),
            Positioned(
              bottom: 10,
              left: -35,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.deepTealBright.withValues(alpha: 0.12),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.10), width: 1.2),
                ),
              ),
            ),
            Positioned(
              top: 55,
              left: 140,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.07),
                ),
              ),
            ),
            Positioned(
              bottom: 25,
              right: 60,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.amberGold.withValues(alpha: 0.08),
                ),
              ),
            ),

            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
              // Row 1: Logo + Actions (Notifications & Profile)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const MedTechEmblem(size: 32),
                      const SizedBox(width: 8),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'MED ',
                              style: GoogleFonts.manrope(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 2,
                              ),
                            ),
                            TextSpan(
                              text: 'TECH',
                              style: GoogleFonts.manrope(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.cyanBright,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      // Notification Bell
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: Badge(
                          isLabelVisible: widget.appState.unreadNotificationsCount > 0,
                          label: Text('${widget.appState.unreadNotificationsCount}'),
                          backgroundColor: AppTheme.statusDanger,
                          child: const Icon(
                            Icons.notifications_none_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => NotificationsScreen(appState: widget.appState),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 4),
                      // Profile Avatar
                      GestureDetector(
                        onTap: () => widget.onNavigateToTab(3), // Profile tab
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.cyanBorder, width: 1.5),
                            color: AppTheme.medicalBlue.withValues(alpha: 0.4),
                          ),
                          child: Center(
                            child: Text(
                              user.name.isNotEmpty ? user.name[0].toUpperCase() : 'H',
                              style: GoogleFonts.manrope(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Row 2: Greeting & Hospital Name
              Text(
                'Good afternoon,',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF94A3B8),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                user.hospitalName ?? (user.organisation.isNotEmpty ? user.organisation : 'Hospital Procurement'),
                style: GoogleFonts.manrope(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.3,
                ),
              ),

              const SizedBox(height: 16),

              // Row 3: Prominent Search Field with Filter Icon (Tapping navigates to Categories / Marketplace)
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () {
                    widget.onNavigateToTab(1); // Jump to marketplace & categories
                  },
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: IgnorePointer(
                      child: TextField(
                        readOnly: true,
                        decoration: InputDecoration(
                          hintText: 'Search medical equipment, products, suppliers...',
                          hintStyle: GoogleFonts.manrope(
                            fontSize: 12.5,
                            color: AppTheme.mutedSlate,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppTheme.deepTeal,
                            size: 22,
                          ),
                          suffixIcon: Container(
                            margin: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: AppTheme.medicalBlueLight,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.tune_rounded,
                              color: AppTheme.medicalBlue,
                              size: 18,
                            ),
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Row 4: Popular Horizontal Chips
              SizedBox(
                height: 32,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categoryChips.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final chip = _categoryChips[index];
                    final isSelected = chip == _selectedCategoryChip;

                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedCategoryChip = chip);
                        if (chip != 'Popular') {
                          final matching = widget.appState.categories.where((c) {
                            final cName = c.name.toLowerCase();
                            final target = chip.toLowerCase();
                            return cName == target || cName.contains(target) || target.contains(cName);
                          }).firstOrNull;

                          if (matching != null) {
                            context.read<MarketplaceBloc>().add(FilterByCategoryEvent(matching.id));
                            context.read<MarketplaceBloc>().add(const SearchProductsEvent(''));
                          } else {
                            context.read<MarketplaceBloc>().add(const FilterByCategoryEvent(null));
                            context.read<MarketplaceBloc>().add(SearchProductsEvent(chip));
                          }
                          widget.onNavigateToTab(1);
                        } else {
                          context.read<MarketplaceBloc>().add(const FilterByCategoryEvent(null));
                          context.read<MarketplaceBloc>().add(const SearchProductsEvent(''));
                          widget.onNavigateToTab(1);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.cyanBright
                              : Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.cyanBright
                                : Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (index == 0) ...[
                              Icon(
                                Icons.local_fire_department_rounded,
                                size: 14,
                                color: isSelected ? AppTheme.navyDark : Colors.amber,
                              ),
                              const SizedBox(width: 4),
                            ],
                            Text(
                              chip,
                              style: GoogleFonts.manrope(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: isSelected ? AppTheme.navyDark : Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 2. PROMOTIONAL HEALTHCARE HERO BANNER CAROUSEL (Smooth Auto-scroll + Swipe)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildHeroBanner() {
    final banners = _heroBanners;
    if (banners.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: [
          SizedBox(
            height: 160,
            child: PageView.builder(
              controller: _bannerController,
              itemCount: banners.length,
              onPageChanged: (index) {
                setState(() => _heroBannerIndex = index);
              },
              itemBuilder: (context, index) {
                final banner = banners[index];
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      colors: banner.gradientColors,
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.deepTeal.withValues(alpha: 0.22),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Right photo of medical doctors and modern equipment
                      Positioned(
                        right: 0,
                        top: 0,
                        bottom: 0,
                        width: 170,
                        child: ClipRRect(
                          borderRadius: const BorderRadius.horizontal(right: Radius.circular(20)),
                          child: ShaderMask(
                            shaderCallback: (rect) {
                              return const LinearGradient(
                                colors: [Colors.transparent, Colors.black],
                                stops: [0.0, 0.45],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ).createShader(rect);
                            },
                            blendMode: BlendMode.dstIn,
                            child: MedicalImage(
                              url: banner.imageUrl,
                              fit: BoxFit.cover,
                              fallbackIcon: Icons.medical_services_rounded,
                            ),
                          ),
                        ),
                      ),

                      // Left Banner Content
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 18, 150, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  banner.title,
                                  style: GoogleFonts.manrope(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    height: 1.2,
                                  ),
                                  maxLines: 2,
                                ),
                                if (banner.subtitle != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    banner.subtitle!,
                                    style: GoogleFonts.manrope(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white.withValues(alpha: 0.82),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                            GestureDetector(
                              onTap: banner.onTap,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                  color: banner.buttonColor,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: banner.buttonColor.withValues(alpha: 0.35),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      banner.buttonText,
                                      style: GoogleFonts.manrope(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: banner.buttonTextColor,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 12,
                                      color: banner.buttonTextColor,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // Interactive Carousel page dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(banners.length, (index) {
              final active = index == _heroBannerIndex;
              return GestureDetector(
                onTap: () {
                  _bannerController.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOutCubic,
                  );
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 22 : 6,
                  height: 5,
                  decoration: BoxDecoration(
                    color: active ? AppTheme.amberGold : const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 3. MARKETPLACE STATISTICS (4 Metric Cards matching reference UI)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildMarketplaceStats() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderGrey),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            _buildStatItem(
              widget.appState.marketplaceStats['verifiedSuppliers'] ?? '${widget.appState.suppliers.length}',
              'Verified\nSuppliers',
              Icons.verified_user_rounded,
              AppTheme.deepTeal,
            ),
            _buildStatDivider(),
            _buildStatItem(
              widget.appState.marketplaceStats['listedProducts'] ?? '${widget.appState.products.length}',
              'Medical\nProducts',
              Icons.medical_services_rounded,
              const Color(0xFF0284C7),
            ),
            _buildStatDivider(),
            _buildStatItem(
              widget.appState.marketplaceStats['hospitalsConnected'] ?? '0',
              'Registered\nHospitals',
              Icons.local_hospital_rounded,
              const Color(0xFF059669),
            ),
            _buildStatDivider(),
            _buildStatItem(
              widget.appState.marketplaceStats['ordersFulfilled'] ?? '${widget.appState.orders.length}',
              'Completed\nOrders',
              Icons.assignment_turned_in_rounded,
              AppTheme.amberGold,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String count, String label, IconData icon, Color color) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 5),
          Text(
            count,
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppTheme.darkSlate,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.mutedSlate,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatDivider() {
    return Container(
      width: 1,
      height: 38,
      color: AppTheme.borderGrey,
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 4. BROWSE BY MEDICAL CATEGORIES (Image-Based Modern Grid)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildCategoriesSection(List<ProductCategory> categories) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            title: 'Categories',
            onViewAll: () => widget.onNavigateToTab(1),
          ),
          const SizedBox(height: 14),

          // 3-Column Image Cards Grid matching the screenshot
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.92,
            ),
            itemBuilder: (context, index) {
              final cat = categories[index];
              return _buildCategoryCard(cat);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(ProductCategory cat) {
    return GestureDetector(
      onTap: () {
        context.read<MarketplaceBloc>().add(FilterByCategoryEvent(cat.id));
        widget.onNavigateToTab(1); // Open Marketplace tab
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Realistic Category Photo
              MedicalImage(
                url: cat.imageUrl,
                fit: BoxFit.cover,
                fallbackIcon: cat.icon,
                fallbackColor: cat.color,
              ),

              // Gradient Overlay
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Color(0xCC061426),
                      Color(0xFA061426),
                    ],
                    stops: [0.3, 0.7, 1.0],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),

              // Category Name & Item Count
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cat.name,
                      style: GoogleFonts.manrope(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.15,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${cat.itemCount}+ sellers',
                      style: GoogleFonts.manrope(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.cyanBright,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 5. TRENDING MEDICAL PRODUCTS (Horizontal Carousel)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildTrendingProducts(List<MedicalProduct> products) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: _buildSectionHeader(
            title: 'Trending Products',
            onViewAll: () => widget.onNavigateToTab(1),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 275,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (context, index) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final product = products[index];
              return _buildHorizontalProductCard(product);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHorizontalProductCard(MedicalProduct product) {
    return GestureDetector(
      onTap: () => _openProductDetails(product),
      child: Container(
        width: 195,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderGrey),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with Verified Badge and Wishlist Heart
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: SizedBox(
                    height: 120,
                    width: double.infinity,
                    child: MedicalImage(
                      url: product.imageUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.amberGoldLight,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppTheme.amberGoldBorder),
                    ),
                    child: Text(
                      'VERIFIED',
                      style: GoogleFonts.manrope(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.amberGoldDark,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.favorite_border_rounded,
                      size: 15,
                      color: AppTheme.mutedSlate,
                    ),
                  ),
                ),
              ],
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: GoogleFonts.manrope(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.darkSlate,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.isQuoteOnly ? 'Price on Request' : '₹ ${product.price.toStringAsFixed(0)} / ${product.unit}',
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.medicalBlue,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.vendor.isNotEmpty ? product.vendor : 'Authorized Distributor',
                    style: GoogleFonts.manrope(
                      fontSize: 10,
                      color: AppTheme.mutedSlate,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),

                  // Rating & Request Quote Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, size: 14, color: AppTheme.amberGold),
                          const SizedBox(width: 2),
                          Text(
                            '${product.rating}',
                            style: GoogleFonts.manrope(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.darkSlate,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => _openRequestQuote(product),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            gradient: AppTheme.loginButtonGradient,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.deepTeal.withValues(alpha: 0.25),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            'Send Enquiry',
                            style: GoogleFonts.manrope(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 6. TOP VERIFIED MEDICAL SUPPLIERS (Horizontal Cards)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildTopSuppliers(List<VerifiedSupplier> suppliers) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: _buildSectionHeader(
            title: 'Top Suppliers',
            onViewAll: () => widget.onNavigateToTab(1),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 195,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            scrollDirection: Axis.horizontal,
            itemCount: suppliers.length,
            separatorBuilder: (context, index) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final sup = suppliers[index];
              return _buildSupplierCard(sup);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSupplierCard(VerifiedSupplier sup) {
    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderGrey),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cover photo with avatar overlapping
          SizedBox(
            height: 72,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: SizedBox(
                    width: double.infinity,
                    height: 72,
                    child: MedicalImage(
                      url: sup.coverUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  bottom: -16,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: sup.avatarColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        sup.avatarText,
                        style: GoogleFonts.manrope(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded, size: 12, color: Colors.amber),
                        const SizedBox(width: 2),
                        Text(
                          '${sup.rating}',
                          style: GoogleFonts.manrope(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Name & Location
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        sup.name,
                        style: GoogleFonts.manrope(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.darkSlate,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(Icons.verified_rounded, size: 14, color: AppTheme.amberGold),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 11, color: AppTheme.mutedSlate),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        sup.location,
                        style: GoogleFonts.manrope(
                          fontSize: 10,
                          color: AppTheme.mutedSlate,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Action Buttons: View Profile & Contact Vendor
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 28),
                          side: const BorderSide(color: AppTheme.medicalBlueBorder),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () => widget.onNavigateToTab(1),
                        child: Text(
                          'Catalog',
                          style: GoogleFonts.manrope(fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.medicalBlue),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.medicalBlue,
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 28),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () => _contactSupplier(sup),
                        child: Text(
                          'Contact',
                          style: GoogleFonts.manrope(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 7. LATEST MEDICAL PRODUCTS (2-Column Grid)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildLatestProducts(List<MedicalProduct> products) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            title: 'Latest Products',
            onViewAll: () => widget.onNavigateToTab(1),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.65,
            ),
            itemBuilder: (context, index) {
              final prod = products[index];
              return _buildGridProductCard(prod);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGridProductCard(MedicalProduct product) {
    return GestureDetector(
      onTap: () => _openProductDetails(product),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderGrey),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: SizedBox(
                height: 105,
                width: double.infinity,
                child: MedicalImage(
                  url: product.imageUrl,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.darkSlate,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    product.brand,
                    style: GoogleFonts.manrope(
                      fontSize: 10,
                      color: AppTheme.mutedSlate,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.isQuoteOnly ? 'Quote on Request' : '₹ ${product.price.toStringAsFixed(0)}',
                    style: GoogleFonts.manrope(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.medicalBlue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 30,
                    decoration: BoxDecoration(
                      gradient: AppTheme.loginButtonGradient,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.deepTeal.withValues(alpha: 0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => _openRequestQuote(product),
                        child: Center(
                          child: Text(
                            'Send Enquiry',
                            style: GoogleFonts.manrope(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 8. UPCOMING MEDICAL EVENTS & CONFERENCES
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildUpcomingEvents(List<MedicalEvent> events) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: _buildSectionHeader(
            title: 'Upcoming Events',
            onViewAll: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UpcomingEventsScreen(events: widget.appState.events),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 180,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            scrollDirection: Axis.horizontal,
            itemCount: events.length,
            separatorBuilder: (context, index) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final evt = events[index];
              return _buildEventCard(evt);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEventCard(MedicalEvent evt) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => UpcomingEventsScreen(
              events: widget.appState.events,
              initialSelectedEventId: evt.id,
            ),
          ),
        );
      },
      child: Container(
        width: 260,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderGrey),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cover photo with Date Badge
          SizedBox(
            height: 90,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: SizedBox(
                    width: double.infinity,
                    height: 90,
                    child: MedicalImage(
                      url: evt.imageUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          evt.dateDay,
                          style: GoogleFonts.manrope(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.medicalBlue,
                          ),
                        ),
                        Text(
                          evt.dateMonth,
                          style: GoogleFonts.manrope(
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.mutedSlate,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF059669), Color(0xFF10B981)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF059669).withValues(alpha: 0.35),
                          blurRadius: 5,
                          offset: const Offset(0, 1.5),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.confirmation_number_outlined, size: 10, color: Colors.white),
                        const SizedBox(width: 3.5),
                        Text(
                          'Free Pass',
                          style: GoogleFonts.manrope(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  evt.title,
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.darkSlate,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  evt.location,
                  style: GoogleFonts.manrope(
                    fontSize: 9.5,
                    color: AppTheme.mutedSlate,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      evt.attendees,
                      style: GoogleFonts.manrope(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.medicalBlue,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: AppTheme.loginButtonGradient,
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.deepTeal.withValues(alpha: 0.28),
                            blurRadius: 4,
                            offset: const Offset(0, 1.5),
                          ),
                        ],
                      ),
                      child: Text(
                        'Register',
                        style: GoogleFonts.manrope(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

  // ─────────────────────────────────────────────────────────────────────────
  // 9. RECENT HOSPITAL ENQUIRIES (Procurement RFQs)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildRecentEnquiries(List<RecentEnquiry> enquiries) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            title: 'Recent Requirements',
            onViewAll: () => widget.onNavigateToTab(2), // Requirements tab
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: enquiries.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final enq = enquiries[index];
              return _buildEnquiryCard(enq);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEnquiryCard(RecentEnquiry enq) {
    return GestureDetector(
      onTap: () => _openRequirementDetails(enq),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderGrey),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: enq.isUrgent ? AppTheme.statusDangerLight : enq.iconBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: (enq.isUrgent ? AppTheme.statusDanger : enq.iconColor).withValues(alpha: 0.2),
                ),
              ),
              child: Icon(
                enq.icon,
                size: 20,
                color: enq.isUrgent ? AppTheme.statusDanger : enq.iconColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    enq.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.darkSlate,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${enq.hospitalName} • Qty: ${enq.quantity}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      fontSize: 10.5,
                      color: AppTheme.mutedSlate,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: enq.isUrgent ? const Color(0xFFFEE2E2) : const Color(0xFFE0F2FE),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    enq.status,
                    style: GoogleFonts.manrope(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: enq.isUrgent ? AppTheme.statusDanger : AppTheme.medicalBlue,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  enq.postedTime,
                  style: GoogleFonts.manrope(
                    fontSize: 9.5,
                    color: AppTheme.lightSlate,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── REUSABLE SECTION HEADER ─────────────────────────────────────────────
  Widget _buildSectionHeader({
    required String title,
    String? subtitle,
    required VoidCallback onViewAll,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.manrope(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppTheme.darkSlate,
                letterSpacing: -0.3,
              ),
            ),
            if (subtitle != null && subtitle.isNotEmpty) ...[
              const SizedBox(height: 1),
              Text(
                subtitle,
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  color: AppTheme.mutedSlate,
                ),
              ),
            ],
          ],
        ),
        GestureDetector(
          onTap: onViewAll,
          child: Row(
            children: [
              Text(
                'View all',
                style: GoogleFonts.manrope(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.medicalBlue,
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: AppTheme.medicalBlue,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
