import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/medical_image.dart';
import '../../widgets/royal_badge.dart';
import '../requirements/request_quote_sheet.dart';
import '../chat/chat_screen.dart';

class ProductDetailsSheet extends StatefulWidget {
  final MedicalProduct product;
  final AppState appState;

  const ProductDetailsSheet({
    super.key,
    required this.product,
    required this.appState,
  });

  @override
  State<ProductDetailsSheet> createState() => _ProductDetailsSheetState();
}

class _ProductDetailsSheetState extends State<ProductDetailsSheet> {
  late int _quantity;

  @override
  void initState() {
    super.initState();
    _quantity = widget.product.minOrderQuantity;
  }

  @override
  Widget build(BuildContext context) {

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.borderGrey,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Row: Category & Badges
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: RoyalBadge(
                          label: widget.product.categoryName.toUpperCase(),
                          type: RoyalBadgeType.gold,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.product.isSterile)
                            const RoyalBadge(
                              label: 'STERILE EO',
                              type: RoyalBadgeType.success,
                              icon: Icons.shield,
                            ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.close, size: 20),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Brand & Name
                  Text(
                    widget.product.brand,
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.medicalBlue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.product.name,
                    style: GoogleFonts.manrope(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.darkSlate,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'SKU: ${widget.product.sku} • Packaging: ${widget.product.unit}',
                    style: GoogleFonts.manrope(fontSize: 12, color: AppTheme.mutedSlate),
                  ),
                  const SizedBox(height: 14),

                  // Product High-Res Photo Card
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      height: 180,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.borderGrey),
                      ),
                      child: MedicalImage(
                        url: widget.product.imageUrl,
                        fit: BoxFit.cover,
                        fallbackIcon: Icons.medical_services_rounded,
                        fallbackColor: AppTheme.primaryTeal,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Stock & Ratings Bar
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.lightBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.borderGrey),
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        children: [
                          _buildHeaderMiniStat(
                            label: 'Availability',
                            value: '${widget.product.stockQuantity} In Stock',
                            color: widget.product.isLowStock ? AppTheme.statusDanger : const Color(0xFF059669),
                          ),
                          const VerticalDivider(width: 16, thickness: 1, color: Color(0xFFE2E8F0)),
                          _buildHeaderMiniStat(
                            label: 'Clinical Rating',
                            value: '★ ${widget.product.rating} (${widget.product.reviewCount})',
                            color: const Color(0xFFD97706),
                          ),
                          const VerticalDivider(width: 16, thickness: 1, color: Color(0xFFE2E8F0)),
                          _buildHeaderMiniStat(
                            label: 'Min Order',
                            value: '${widget.product.minOrderQuantity} ${widget.product.unit}',
                            color: AppTheme.darkSlate,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Description
                  Text(
                    'Clinical Description',
                    style: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.darkSlate),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.product.description,
                    style: GoogleFonts.manrope(fontSize: 13, color: const Color(0xFF475569), height: 1.5),
                  ),
                  const SizedBox(height: 20),

                  // Certifications
                  Text(
                    'Regulatory & Quality Certifications',
                    style: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.darkSlate),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.product.certifications.map((cert) {
                      return RoyalBadge(
                        label: cert,
                        type: RoyalBadgeType.info,
                        icon: Icons.verified,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Bulk Tier Pricing Table if available
                  if (widget.product.bulkTiers.isNotEmpty) ...[
                    Text(
                      'Hospital Tier Bulk Contract Pricing',
                      style: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.darkSlate),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.borderGrey),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            color: const Color(0xFFF1F5F9),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 4,
                                  child: Text('Quantity Range', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.darkSlate)),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: Text('Contract Rate', textAlign: TextAlign.center, style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.darkSlate)),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: Text('Savings', textAlign: TextAlign.end, style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.darkSlate)),
                                ),
                              ],
                            ),
                          ),
                          _buildTierRow('Standard (1-${widget.product.bulkTiers.first.minQuantity - 1})', '\$${widget.product.price.toStringAsFixed(2)}', 'Base Price'),
                          ...widget.product.bulkTiers.map((tier) {
                            return _buildTierRow(
                              '${tier.minQuantity}+ Units',
                              '\$${tier.pricePerUnit.toStringAsFixed(2)}',
                              '-${tier.discountPercent.toStringAsFixed(1)}%',
                              isHighlight: _quantity >= tier.minQuantity,
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Technical Specifications
                  Text(
                    'Technical Specifications',
                    style: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.darkSlate),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.borderGrey),
                    ),
                    child: Column(
                      children: widget.product.specifications.entries.map((entry) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: const BoxDecoration(
                            border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 100,
                                child: Text(
                                  entry.key,
                                  style: GoogleFonts.manrope(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.mutedSlate,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  entry.value,
                                  textAlign: TextAlign.end,
                                  style: GoogleFonts.manrope(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.darkSlate,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Vendor & Delivery Information
                  Text(
                    'Supplier & Logistics Information',
                    style: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.darkSlate),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: const Color(0xFFCCFBF1), // Soft vibrant teal
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.domain_verification_rounded, size: 20, color: Color(0xFF0F766E)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          widget.product.vendor,
                                          style: GoogleFonts.manrope(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppTheme.darkSlate,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(Icons.verified_rounded, size: 15, color: Color(0xFF0D9488)),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${widget.product.location} • Verified OEM Manufacturer',
                                    style: GoogleFonts.manrope(fontSize: 10.5, fontWeight: FontWeight.w600, color: AppTheme.mutedSlate),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(height: 1, color: Color(0xFFE2E8F0)),
                        ),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF), // Soft medical blue
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.local_shipping_rounded, size: 18, color: Color(0xFF2563EB)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Delivery: 3-7 Business Days • Direct Cold-Chain & Batch Traceability',
                                style: GoogleFonts.manrope(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.darkSlate),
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
          ),

          // Bottom Action Bar: Request Quote & Contact Vendor
          Container(
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppTheme.borderGrey)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => B2BChatScreen(
                            appState: widget.appState,
                            recipientId: widget.product.vendorId ?? '',
                            initialRecipientName: widget.product.vendor,
                            contextTitle: 'Inquiry: ${widget.product.name}',
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: const Color(0xFFF0FDFA),
                      foregroundColor: AppTheme.deepTeal,
                      side: const BorderSide(color: AppTheme.deepTeal, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.forum_rounded, size: 17, color: AppTheme.deepTeal),
                    label: Text(
                      'Contact Vendor',
                      style: GoogleFonts.manrope(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.deepTeal,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: AppTheme.loginButtonGradient,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.deepTeal.withValues(alpha: 0.28),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          final p = widget.product;
                          final s = widget.appState;
                          Navigator.pop(context);
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) => RequestQuoteSheet(initialProduct: p, appState: s),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.request_quote_outlined, size: 16, color: Colors.white),
                              const SizedBox(width: 6),
                              Text('Request Quote', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                            ],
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
    );
  }

  Widget _buildHeaderMiniStat({required String label, required String value, required Color color}) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.manrope(fontSize: 11, color: AppTheme.mutedSlate),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w800, color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildTierRow(String range, String price, String savings, {bool isHighlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      color: isHighlight ? AppTheme.royalGoldLight.withValues(alpha: 0.4) : Colors.transparent,
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              range,
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: isHighlight ? FontWeight.w800 : FontWeight.w500,
                color: AppTheme.darkSlate,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              price,
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: isHighlight ? AppTheme.royalGold : AppTheme.darkSlate,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              savings,
              textAlign: TextAlign.end,
              style: GoogleFonts.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: isHighlight ? const Color(0xFF059669) : AppTheme.mutedSlate,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
