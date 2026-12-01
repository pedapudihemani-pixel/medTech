import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../models/requirement.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'medical_image.dart';

// ═════════════════════════════════════════════════════════════════════════════
// 1. REUSABLE PRODUCT CARD (Square Card Layout, 2-Column Grid)
// ═════════════════════════════════════════════════════════════════════════════
class AppProductCard extends StatelessWidget {
  final MedicalProduct product;
  final VoidCallback onTap;
  final VoidCallback onRequestQuote;

  const AppProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onRequestQuote,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Consistent Square Aspect Ratio Image Container
              AspectRatio(
                aspectRatio: 1.25,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      color: const Color(0xFFF8FAFC),
                      child: MedicalImage(
                        url: product.imageUrl,
                        fit: BoxFit.cover,
                        fallbackColor: AppTheme.deepTeal,
                      ),
                    ),
                    // Rating Badge
                    Positioned(
                      top: 7,
                      right: 7,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5.5, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded, size: 11, color: Color(0xFFFBBF24)),
                            const SizedBox(width: 2.5),
                            Text(
                              product.rating.toStringAsFixed(1),
                              style: GoogleFonts.manrope(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Sterile Badge
                    if (product.isSterile)
                      Positioned(
                        top: 7,
                        left: 7,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF059669),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'STERILE',
                            style: GoogleFonts.manrope(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Details Area
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(9, 7, 9, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.brand.toUpperCase(),
                            style: GoogleFonts.manrope(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.deepTeal,
                              letterSpacing: 0.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 1.5),
                          Text(
                            product.name,
                            style: GoogleFonts.manrope(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.darkSlate,
                              height: 1.2,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (product.isQuoteOnly)
                            Text(
                              'Price on Quote',
                              style: GoogleFonts.manrope(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.deepTeal,
                              ),
                            )
                          else
                            Row(
                              children: [
                                Text(
                                  '₹${product.price.toStringAsFixed(0)}',
                                  style: GoogleFonts.manrope(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.midnightNavy,
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    ' / ${product.unit}',
                                    style: GoogleFonts.manrope(
                                      fontSize: 9,
                                      color: AppTheme.mutedSlate,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 5),
                          Container(
                            width: double.infinity,
                            height: 27,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppTheme.midnightNavy, AppTheme.deepTeal],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(7),
                                onTap: onRequestQuote,
                                child: Center(
                                  child: Text(
                                    'Request Quote',
                                    style: GoogleFonts.manrope(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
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

// ═════════════════════════════════════════════════════════════════════════════
// 2. REUSABLE CATEGORY CARD (Parent Category with Subcategories Grid)
// ═════════════════════════════════════════════════════════════════════════════
class AppCategoryCard extends StatelessWidget {
  final ProductCategory category;
  final VoidCallback onTap;
  final ValueChanged<String>? onSubcategorySelected;

  const AppCategoryCard({
    super.key,
    required this.category,
    required this.onTap,
    this.onSubcategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderGrey),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner with category image & icon
          InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 100,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (category.imageUrl != null)
                    MedicalImage(
                      url: category.imageUrl!,
                      fit: BoxFit.cover,
                      fallbackColor: AppTheme.midnightNavy,
                    )
                  else
                    Container(color: AppTheme.midnightNavy),
                  // Gradient overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.midnightNavy.withValues(alpha: 0.75),
                          AppTheme.deepTeal.withValues(alpha: 0.75),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                  // Content
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: Icon(category.icon, size: 22, color: AppTheme.deepTeal),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                category.name,
                                style: GoogleFonts.manrope(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${category.itemCount} Equipment Models',
                                style: GoogleFonts.manrope(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 14),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Subcategories Section
          if (category.subcategories.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Subcategories:',
                    style: GoogleFonts.manrope(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.mutedSlate,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: category.subcategories.map((sub) {
                      return InkWell(
                        onTap: () {
                          if (onSubcategorySelected != null) {
                            onSubcategorySelected!(sub);
                          } else {
                            onTap();
                          }
                        },
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.subdirectory_arrow_right_rounded, size: 11, color: AppTheme.deepTeal),
                              const SizedBox(width: 4),
                              Text(
                                sub,
                                style: GoogleFonts.manrope(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.darkSlate,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// 3. REUSABLE REQUIREMENT CARD
// ═════════════════════════════════════════════════════════════════════════════
class AppRequirementCard extends StatelessWidget {
  final ProcurementRequirement requirement;
  final VoidCallback onCompareQuotes;
  final VoidCallback onOpenChat;
  final VoidCallback? onOpenOrder;

  const AppRequirementCard({
    super.key,
    required this.requirement,
    required this.onCompareQuotes,
    required this.onOpenChat,
    this.onOpenOrder,
  });

  @override
  Widget build(BuildContext context) {
    final quoteCount = requirement.quotations.length;
    final hasAccepted = requirement.quotations.any((q) => q.status == QuotationStatus.accepted);
    final daysRemaining = requirement.neededByDate.difference(DateTime.now()).inDays;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderGrey),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Reference ID + Category + Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'RFQ #${requirement.id.replaceAll('rfq_', '').toUpperCase()}',
                      style: GoogleFonts.manrope(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.midnightNavy,
                      ),
                    ),
                  ),
                ],
              ),
              AppStatusBadge(
                status: requirement.status,
                quoteCount: quoteCount,
                hasAcceptedQuote: hasAccepted,
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Product Name
          Text(
            requirement.productName,
            style: GoogleFonts.manrope(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: AppTheme.midnightNavy,
            ),
          ),
          const SizedBox(height: 6),

          // Specifications / Description
          Text(
            requirement.specifications,
            style: GoogleFonts.manrope(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: AppTheme.mutedSlate,
              height: 1.35,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),

          // Structured Data Strip (Qty, Budget, Needed By, Location)
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _DetailColumn(
                    icon: Icons.inventory_2_outlined,
                    label: 'Quantity',
                    value: '${requirement.quantity} ${requirement.unit}',
                  ),
                ),
                Container(width: 1, height: 26, color: const Color(0xFFE2E8F0)),
                Expanded(
                  child: _DetailColumn(
                    icon: Icons.currency_rupee_rounded,
                    label: 'Target Budget',
                    value: requirement.targetPrice != null ? formatInr(requirement.targetPrice!) : 'Open',
                  ),
                ),
                Container(width: 1, height: 26, color: const Color(0xFFE2E8F0)),
                Expanded(
                  child: _DetailColumn(
                    icon: Icons.event_available_outlined,
                    label: 'Needed By',
                    value: daysRemaining > 0 ? '$daysRemaining days left' : 'Urgent',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Delivery Location
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 13, color: AppTheme.deepTeal),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  requirement.deliveryLocation,
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.darkSlate,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Actions Row
          Row(
            children: [
              if (quoteCount > 0)
                Expanded(
                  child: AppCustomButton(
                    label: 'Compare $quoteCount Quotes',
                    icon: Icons.compare_arrows_rounded,
                    onPressed: onCompareQuotes,
                  ),
                )
              else if (hasAccepted && onOpenOrder != null)
                Expanded(
                  child: AppCustomButton(
                    label: 'Track Order',
                    icon: Icons.local_shipping_outlined,
                    onPressed: onOpenOrder,
                  ),
                )
              else
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onCompareQuotes,
                    icon: const Icon(Icons.hourglass_empty_rounded, size: 14),
                    label: Text(
                      'Awaiting Quotes',
                      style: GoogleFonts.manrope(fontSize: 11.5, fontWeight: FontWeight.w700),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.amberGoldDark,
                      side: const BorderSide(color: AppTheme.amberGoldBorder),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: onOpenChat,
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18, color: AppTheme.deepTeal),
                tooltip: 'Chat with supplier',
                style: IconButton.styleFrom(
                  backgroundColor: AppTheme.deepTealLight,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.all(9),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailColumn extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailColumn({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(fontSize: 9.5, color: AppTheme.mutedSlate, fontWeight: FontWeight.w500),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.manrope(fontSize: 11, color: AppTheme.midnightNavy, fontWeight: FontWeight.w700),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// 4. REUSABLE STATUS BADGES (Pending, Quotation Received, Accepted, Completed)
// ═════════════════════════════════════════════════════════════════════════════
class AppStatusBadge extends StatelessWidget {
  final RequirementStatus status;
  final int quoteCount;
  final bool hasAcceptedQuote;

  const AppStatusBadge({
    super.key,
    required this.status,
    this.quoteCount = 0,
    this.hasAcceptedQuote = false,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color border;
    Color textColor;
    IconData icon;
    String label;

    if (status == RequirementStatus.finalized || hasAcceptedQuote) {
      bg = const Color(0xFFECFDF5);
      border = const Color(0xFFA7F3D0);
      textColor = const Color(0xFF059669);
      icon = Icons.check_circle_rounded;
      label = 'Accepted';
    } else if (status == RequirementStatus.vendorResponses || quoteCount > 0) {
      bg = const Color(0xFFF0FDFA);
      border = const Color(0xFF99F6E4);
      textColor = AppTheme.deepTeal;
      icon = Icons.local_offer_rounded;
      label = '$quoteCount Quotes Received';
    } else {
      bg = const Color(0xFFFEF3C7);
      border = const Color(0xFFFDE68A);
      textColor = const Color(0xFFD97706);
      icon = Icons.hourglass_top_rounded;
      label = 'Pending Quotes';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: textColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// 5. REUSABLE CUSTOM BUTTON (Login Button Gradient / Outlined)
// ═════════════════════════════════════════════════════════════════════════════
class AppCustomButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;
  final bool isOutlined;
  final double height;

  const AppCustomButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.loading = false,
    this.isOutlined = false,
    this.height = 38,
  });

  @override
  Widget build(BuildContext context) {
    if (isOutlined) {
      return SizedBox(
        height: height,
        child: OutlinedButton(
          onPressed: loading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppTheme.deepTeal, width: 1.2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: 14, color: AppTheme.deepTeal), const SizedBox(width: 6)],
              Text(
                label,
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.deepTeal,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.midnightNavy, AppTheme.deepTeal],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AppTheme.deepTeal.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: loading ? null : onPressed,
          child: Center(
            child: loading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (icon != null) ...[Icon(icon, size: 14, color: Colors.white), const SizedBox(width: 6)],
                      Text(
                        label,
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// 6. REUSABLE TEXT FIELD
// ═════════════════════════════════════════════════════════════════════════════
class AppTextField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType keyboardType;
  final int maxLines;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;

  const AppTextField({
    super.key,
    required this.label,
    required this.hint,
    this.controller,
    this.onChanged,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.maxLength,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppTheme.midnightNavy,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          onChanged: onChanged,
          keyboardType: keyboardType,
          maxLines: maxLines,
          maxLength: maxLength,
          inputFormatters: inputFormatters,
          buildCounter: maxLength != null
              ? (context, {required currentLength, required isFocused, maxLength}) => null
              : null,
          style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.darkSlate),
          decoration: InputDecoration(
            counterText: '',
            hintText: hint,
            hintStyle: GoogleFonts.manrope(fontSize: 13, color: AppTheme.mutedSlate),
            prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 18, color: AppTheme.deepTeal) : null,
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.borderGrey),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.borderGrey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.deepTeal, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// 7. REUSABLE EMPTY STATE
// ═════════════════════════════════════════════════════════════════════════════
class AppEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? buttonText;
  final VoidCallback? onButtonPressed;

  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.buttonText,
    this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppTheme.deepTealLight,
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.deepTealBorder),
              ),
              child: Icon(icon, size: 34, color: AppTheme.deepTeal),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: GoogleFonts.manrope(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.midnightNavy,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: GoogleFonts.manrope(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: AppTheme.mutedSlate,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            if (buttonText != null && onButtonPressed != null) ...[
              const SizedBox(height: 20),
              AppCustomButton(
                label: buttonText!,
                onPressed: onButtonPressed,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// 8. UNIVERSAL AVATAR IMAGE COMPONENT (Base64, Network URL, Local File)
// ═════════════════════════════════════════════════════════════════════════════
class AppAvatarImage extends StatelessWidget {
  final String? avatarUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;

  const AppAvatarImage({
    super.key,
    required this.avatarUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = placeholder ??
        Center(
          child: Icon(Icons.person, color: Colors.white.withValues(alpha: 0.9), size: 28),
        );

    if (avatarUrl == null || avatarUrl!.isEmpty) {
      return fallback;
    }

    final url = avatarUrl!;

    // 1. Base64 Data URI (Real-time camera / gallery capture)
    if (url.startsWith('data:image')) {
      try {
        final commaIndex = url.indexOf(',');
        final base64Str = commaIndex != -1 ? url.substring(commaIndex + 1) : url;
        final bytes = base64Decode(base64Str);
        return Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, _, _) => fallback,
        );
      } catch (_) {
        return fallback;
      }
    }

    // 2. HTTP / HTTPS Network URL
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return Image.network(
        url,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => fallback,
      );
    }

    // 3. Local Device File Path (Native Mobile)
    if (!kIsWeb) {
      try {
        final file = File(url);
        if (file.existsSync()) {
          return Image.file(
            file,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (_, _, _) => fallback,
          );
        }
      } catch (_) {}
    }

    return fallback;
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// 9. PROFILE IMAGE PICKER SHEET (Device Camera & Gallery in Real-Time)
// ═════════════════════════════════════════════════════════════════════════════
class AppProfileImagePicker {
  static void show(
    BuildContext context, {
    required String? currentImageUrl,
    required ValueChanged<String> onImageSelected,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ProfileImagePickerSheet(
        currentImageUrl: currentImageUrl,
        onImageSelected: onImageSelected,
      ),
    );
  }
}

class _ProfileImagePickerSheet extends StatelessWidget {
  final String? currentImageUrl;
  final ValueChanged<String> onImageSelected;

  const _ProfileImagePickerSheet({
    required this.currentImageUrl,
    required this.onImageSelected,
  });

  Future<void> _pickFromSource(BuildContext context, ImageSource source) async {
    // 1. Immediately close the bottom sheet so there is no hanging sheet or nested sheets
    Navigator.of(context).pop();

    try {
      final picker = ImagePicker();
      final XFile? file = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
        preferredCameraDevice: CameraDevice.front,
      );

      if (file != null) {
        final bytes = await file.readAsBytes();
        final base64Str = base64Encode(bytes);
        final mime = file.mimeType ?? 'image/jpeg';
        final dataUri = 'data:$mime;base64,$base64Str';

        // Notify parent callback directly with base64 image data
        onImageSelected(dataUri);
      }
    } catch (e) {
      debugPrint('Error picking profile image: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFCBD5E1),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(width: 32),
              Text(
                'Select Profile Photo',
                style: GoogleFonts.manrope(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.midnightNavy,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 22, color: Color(0xFF64748B)),
                splashRadius: 20,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Choose image source to update your profile photo',
            style: GoogleFonts.manrope(
              fontSize: 12,
              color: AppTheme.mutedSlate,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),

          // Two Action Options Only: Camera & Gallery
          Row(
            children: [
              Expanded(
                child: _OptionCard(
                  icon: Icons.camera_alt_rounded,
                  label: 'Open Camera',
                  subtitle: 'Take live photo',
                  color: AppTheme.deepTeal,
                  onTap: () => _pickFromSource(context, ImageSource.camera),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _OptionCard(
                  icon: Icons.photo_library_rounded,
                  label: 'Phone Gallery',
                  subtitle: 'Choose from photos',
                  color: const Color(0xFF2563EB),
                  onTap: () => _pickFromSource(context, ImageSource.gallery),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _OptionCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.22), width: 1.2),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: GoogleFonts.manrope(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: AppTheme.mutedSlate,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// 10. UNIFIED INSTITUTIONAL APP BAR
// Standardized across all screens: consistent typography, 1px institutional
// divider, and uniform Icons.arrow_back_rounded back navigation.
// ═════════════════════════════════════════════════════════════════════════════
class AppCustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final bool useBrandGradient;
  final PreferredSizeWidget? bottom;
  final Widget? titleWidget;

  const AppCustomAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.showBackButton = true,
    this.onBackPressed,
    this.useBrandGradient = false,
    this.bottom,
    this.titleWidget,
  });

  @override
  Size get preferredSize => Size.fromHeight(bottom == null ? 56 : 56 + bottom!.preferredSize.height);

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.canPop(context);
    final shouldShowBack = showBackButton && canPop;
    final Color contentColor = useBrandGradient ? Colors.white : AppTheme.midnightNavy;

    return AppBar(
      backgroundColor: useBrandGradient ? null : Colors.white,
      flexibleSpace: useBrandGradient
          ? Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.midnightNavy, AppTheme.deepTeal],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            )
          : null,
      elevation: 0,
      centerTitle: false,
      titleSpacing: shouldShowBack ? 0 : 20,
      surfaceTintColor: Colors.transparent,
      leading: shouldShowBack
          ? IconButton(
              icon: Icon(
                Icons.arrow_back_rounded,
                color: contentColor,
                size: 22,
              ),
              tooltip: 'Back',
              onPressed: onBackPressed ?? () => Navigator.pop(context),
            )
          : null,
      title: titleWidget ??
          (subtitle != null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.manrope(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: contentColor,
                        letterSpacing: -0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      subtitle!,
                      style: GoogleFonts.manrope(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: useBrandGradient ? Colors.white.withValues(alpha: 0.8) : AppTheme.mutedSlate,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                )
              : Text(
                  title,
                  style: GoogleFonts.manrope(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: contentColor,
                    letterSpacing: -0.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )),
      bottom: bottom ??
          (useBrandGradient
              ? null
              : const PreferredSize(
                  preferredSize: Size.fromHeight(1),
                  child: Divider(height: 1, color: Color(0xFFE2E8F0)),
                )),
      actions: actions,
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// 11. PROFESSIONAL ENTERPRISE SIGN OUT CONFIRMATION DIALOG
// ═════════════════════════════════════════════════════════════════════════════
Future<bool?> showAppSignOutDialog(
  BuildContext context, {
  required VoidCallback onConfirm,
  bool isVendor = false,
  String? accountName,
}) {
  final defaultAccountName = isVendor
      ? (accountName ?? 'Authorized Vendor Account')
      : (accountName ?? 'Hospital Procurement Account');

  return showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      backgroundColor: Colors.white,
      elevation: 16,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Security / Logout Icon Header
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFFEE2E2), width: 2),
                ),
                child: const Center(
                  child: Icon(
                    Icons.logout_rounded,
                    size: 26,
                    color: Color(0xFFDC2626),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Title
              Text(
                'Sign Out',
                style: GoogleFonts.manrope(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.midnightNavy,
                  letterSpacing: -0.3,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),

              // Account badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isVendor ? Icons.storefront_rounded : Icons.local_hospital_rounded,
                      size: 14,
                      color: AppTheme.deepTeal,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        defaultAccountName,
                        style: GoogleFonts.manrope(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.midnightNavy,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Professional Description
              Text(
                isVendor
                    ? 'Are you sure you want to sign out of your vendor portal session? You will need your login credentials to access active tenders, submit quotations, and manage fulfillment shipments.'
                    : 'Are you sure you want to sign out of your hospital portal session? You will need your procurement credentials to access active RFQs, live orders, and supplier messages.',
                style: GoogleFonts.manrope(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.mutedSlate,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12.5),
                        side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.manrope(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.darkSlate,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFDC2626), Color(0xFFB91C1C)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFDC2626).withValues(alpha: 0.32),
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
                            Navigator.pop(ctx, true);
                            onConfirm();
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.logout_rounded, size: 16, color: Colors.white),
                              const SizedBox(width: 6),
                              Text(
                                'Sign Out',
                                style: GoogleFonts.manrope(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
