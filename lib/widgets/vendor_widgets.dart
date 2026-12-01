import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/procurement_order.dart';
import '../models/requirement.dart';
import '../screens/chat/chat_screen.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

/// A hospital requirement as seen by a medical equipment vendor:
/// Displays tender details, technical specs, and lets the vendor submit or revise a quotation,
/// contact the hospital buyer directly, or view the resulting purchase order.
class VendorRfqCard extends StatelessWidget {
  final ProcurementRequirement requirement;
  final AppState appState;
  final VoidCallback onSubmitQuote;
  final VoidCallback onViewOrders;

  const VendorRfqCard({
    super.key,
    required this.requirement,
    required this.appState,
    required this.onSubmitQuote,
    required this.onViewOrders,
  });

  void _openChat(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => B2BChatScreen(
          appState: appState,
          recipientId: requirement.buyerId,
          initialRecipientName: requirement.buyerName.isNotEmpty ? requirement.buyerName : requirement.hospitalName,
          contextTitle: 'Inquiry: ${requirement.productName} (RFQ #${requirement.id})',
        ),
      ),
    );
  }

  Widget _buildCategoryBadge(String categoryId) {
    String label = 'Equipment';
    IconData icon = Icons.medical_services_outlined;
    Color color = AppTheme.medicalBlue;

    final cat = categoryId.toLowerCase();
    if (cat.contains('imaging') || cat.contains('radiology')) {
      label = 'Imaging';
      icon = Icons.view_in_ar_rounded;
      color = const Color(0xFF6366F1);
    } else if (cat.contains('surgical') || cat.contains('ot')) {
      label = 'Surgical';
      icon = Icons.healing_rounded;
      color = const Color(0xFFD97706);
    } else if (cat.contains('consumables') || cat.contains('pharma')) {
      label = 'Consumables';
      icon = Icons.clean_hands_rounded;
      color = const Color(0xFFE11D48);
    } else if (cat.contains('diagnostic')) {
      label = 'Diagnostic';
      icon = Icons.monitor_heart_rounded;
      color = const Color(0xFF0D9488);
    } else if (cat.contains('icu') || cat.contains('critical')) {
      label = 'ICU';
      icon = Icons.air_rounded;
      color = const Color(0xFF2563EB);
    } else if (cat.contains('cardio')) {
      label = 'Cardiology';
      icon = Icons.favorite_rounded;
      color = const Color(0xFFE11D48);
    } else if (cat.contains('neonatal') || cat.contains('pediatric')) {
      label = 'NICU';
      icon = Icons.child_care_rounded;
      color = const Color(0xFF0284C7);
    } else if (cat.contains('sterilization') || cat.contains('cssd')) {
      label = 'Sterilization';
      icon = Icons.sanitizer_rounded;
      color = const Color(0xFF059669);
    } else if (cat.contains('rehab')) {
      label = 'Rehab';
      icon = Icons.accessibility_new_rounded;
      color = const Color(0xFF7C3AED);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  void _showVendorRequirementDossier(BuildContext context, ProcurementRequirement req) {
    final daysRemaining = req.neededByDate.difference(DateTime.now()).inDays;
    final mine = appState.myQuotationFor(req);
    final finalized = req.status == RequirementStatus.finalized;
    final won = mine != null && mine.status == QuotationStatus.accepted;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.88,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Grab Handle
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Reference & Status Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'RFQ #${req.id.replaceAll('rfq_', '').toUpperCase()}',
                            style: GoogleFonts.manrope(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.darkSlate,
                            ),
                          ),
                        ),
                        _buildCategoryBadge(req.categoryId),
                        if (won)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFA7F3D0)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.emoji_events_rounded, size: 12, color: Color(0xFF059669)),
                                const SizedBox(width: 4),
                                Text(
                                  'Awarded / Won',
                                  style: GoogleFonts.manrope(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF059669),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else if (mine != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFBFDBFE)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.check_circle_rounded, size: 12, color: AppTheme.deepTeal),
                                const SizedBox(width: 4),
                                Text(
                                  'Quotation Submitted',
                                  style: GoogleFonts.manrope(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.deepTeal,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFBFDBFE)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.verified_rounded, size: 12, color: AppTheme.medicalBlue),
                                const SizedBox(width: 4),
                                Text(
                                  'NABH Verified Hospital',
                                  style: GoogleFonts.manrope(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.medicalBlue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => Navigator.pop(ctx),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Icon(Icons.close_rounded, size: 18, color: AppTheme.mutedSlate),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Product Title
              Text(
                req.productName,
                style: GoogleFonts.manrope(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.midnightNavy,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 6),

              // Hospital & Delivery Location
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 14, color: AppTheme.deepTeal),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${req.hospitalName} • ${req.deliveryLocation.isNotEmpty ? req.deliveryLocation : req.location}',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        color: AppTheme.mutedSlate,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ── Key Requisition Specs Grid ──
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildSpecCol(
                            label: 'Required Quantity',
                            value: '${req.quantity} ${req.unit}',
                            icon: Icons.inventory_2_outlined,
                          ),
                        ),
                        Container(width: 1, height: 32, color: const Color(0xFFE2E8F0)),
                        Expanded(
                          child: _buildSpecCol(
                            label: 'Target Budget',
                            value: req.targetPrice != null ? formatInr(req.targetPrice!) : 'Competitive / Open',
                            icon: Icons.payments_outlined,
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(height: 1, color: Color(0xFFE2E8F0)),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _buildSpecCol(
                            label: 'Delivery Deadline',
                            value: daysRemaining > 0 ? '$daysRemaining days left' : 'Immediate / Urgent',
                            icon: Icons.event_available_outlined,
                            highlight: daysRemaining <= 7,
                          ),
                        ),
                        Container(width: 1, height: 32, color: const Color(0xFFE2E8F0)),
                        Expanded(
                          child: _buildSpecCol(
                            label: 'Requisition Date',
                            value: DateFormat('dd MMM yyyy').format(req.createdAt),
                            icon: Icons.calendar_today_outlined,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // ── Brief Description & Clinical Specifications ──
              Text(
                'Brief Description & Technical Specifications',
                style: GoogleFonts.manrope(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.midnightNavy,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.description_rounded, size: 16, color: AppTheme.deepTeal),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            req.specifications.isNotEmpty
                                ? req.specifications
                                : 'Standard hospital clinical procurement specifications apply. CDSCO and ISO 13485 certification mandatory.',
                            style: GoogleFonts.manrope(
                              fontSize: 12.5,
                              height: 1.5,
                              color: const Color(0xFF334155),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (req.attachmentName != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.deepTealBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.attach_file_rounded, size: 14, color: AppTheme.deepTeal),
                            const SizedBox(width: 6),
                            Text(
                              req.attachmentName!,
                              style: GoogleFonts.manrope(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.deepTeal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── Commercial Quotation Section ──
              if (mine != null) ...[
                Text(
                  'Your Submitted Quotation',
                  style: GoogleFonts.manrope(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.midnightNavy,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Quotation Total',
                            style: GoogleFonts.manrope(fontSize: 12, color: AppTheme.mutedSlate, fontWeight: FontWeight.w600),
                          ),
                          Text(
                            mine.formattedTotalPrice,
                            style: GoogleFonts.manrope(fontSize: 17, fontWeight: FontWeight.w900, color: AppTheme.deepTeal),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Unit Price: ${formatInr(mine.unitPrice)} • Delivery: ${mine.deliveryDays} days • Warranty: ${mine.warrantyMonths} months',
                        style: GoogleFonts.manrope(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppTheme.darkSlate),
                      ),
                      if (mine.additionalNotes.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Notes: ${mine.additionalNotes}',
                          style: GoogleFonts.manrope(fontSize: 11.5, color: const Color(0xFF475569)),
                        ),
                      ],
                    ],
                  ),
                ),
                if (won) ...[
                  const SizedBox(height: 14),
                  Container(
                    height: 44,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: AppTheme.loginButtonGradient,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.deepTeal.withValues(alpha: 0.28),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          Navigator.pop(ctx);
                          onViewOrders();
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.local_shipping_outlined, size: 17, color: Colors.white),
                            const SizedBox(width: 8),
                            Text(
                              'View Order & Begin Processing',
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
                ] else if (!finalized) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: AppTheme.loginButtonGradient,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.deepTeal.withValues(alpha: 0.28),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () {
                                Navigator.pop(ctx);
                                onSubmitQuote();
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.edit_note_rounded, size: 17, color: Colors.white),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Revise Quotation',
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
                      const SizedBox(width: 10),
                      InkWell(
                        onTap: () {
                          Navigator.pop(ctx);
                          _openChat(context);
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          height: 44,
                          width: 48,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFCBD5E1)),
                          ),
                          child: const Icon(Icons.chat_bubble_outline_rounded, size: 20, color: AppTheme.deepTeal),
                        ),
                      ),
                    ],
                  ),
                ],
              ] else if (finalized) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lock_outline_rounded, size: 18, color: AppTheme.mutedSlate),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'This procurement tender has been closed by the hospital.',
                          style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.mutedSlate),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 46,
                        decoration: BoxDecoration(
                          gradient: AppTheme.loginButtonGradient,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.deepTeal.withValues(alpha: 0.28),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () {
                              Navigator.pop(ctx);
                              onSubmitQuote();
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.send_rounded, size: 16, color: Colors.white),
                                const SizedBox(width: 8),
                                Text(
                                  'Submit Commercial Quotation',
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
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: () {
                        Navigator.pop(ctx);
                        _openChat(context);
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        height: 46,
                        width: 48,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: const Icon(Icons.chat_bubble_outline_rounded, size: 20, color: AppTheme.deepTeal),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final req = requirement;
    final mine = appState.myQuotationFor(req);
    final finalized = req.status == RequirementStatus.finalized;
    final daysLeft = req.neededByDate.difference(DateTime.now()).inDays;
    final otherQuotesCount = req.quotations.length;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showVendorRequirementDossier(context, req),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: RFQ Reference, Category Tag & Countdown / Status
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'RFQ #${req.id.replaceAll('rfq_', '').toUpperCase()}',
                            style: GoogleFonts.manrope(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.darkSlate,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildCategoryBadge(req.categoryId),
                      ],
                    ),
                    if (mine != null && !finalized)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle_rounded, size: 12, color: AppTheme.deepTeal),
                            const SizedBox(width: 4),
                            Text(
                              'Quoted',
                              style: GoogleFonts.manrope(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.deepTeal,
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (finalized)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                        decoration: BoxDecoration(
                          color: mine?.status == QuotationStatus.accepted ? const Color(0xFFECFDF5) : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: mine?.status == QuotationStatus.accepted ? const Color(0xFFA7F3D0) : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              mine?.status == QuotationStatus.accepted ? Icons.emoji_events_rounded : Icons.lock_outline_rounded,
                              size: 12,
                              color: mine?.status == QuotationStatus.accepted ? const Color(0xFF059669) : AppTheme.mutedSlate,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              mine?.status == QuotationStatus.accepted ? 'Awarded' : 'Closed',
                              style: GoogleFonts.manrope(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: mine?.status == QuotationStatus.accepted ? const Color(0xFF059669) : AppTheme.mutedSlate,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Row(
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            size: 13,
                            color: daysLeft <= 7 ? AppTheme.statusDanger : AppTheme.mutedSlate,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            daysLeft > 0 ? '$daysLeft days left' : 'Due today',
                            style: GoogleFonts.manrope(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: daysLeft <= 7 ? AppTheme.statusDanger : AppTheme.mutedSlate,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),

              // Requested Product Name
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Text(
                  req.productName,
                  style: GoogleFonts.manrope(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.midnightNavy,
                    height: 1.25,
                  ),
                ),
              ),

              // Hospital Name & City
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 5, 16, 12),
                child: Row(
                  children: [
                    const Icon(Icons.local_hospital_outlined, size: 14, color: AppTheme.deepTeal),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${req.hospitalName} • ${req.location}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.manrope(
                          fontSize: 11.5,
                          color: AppTheme.mutedSlate,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Specs Box: Quantity, Budget, Delivery Target
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFF1F5F9)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildSpecCol(
                        label: 'Required Qty',
                        value: '${req.quantity} ${req.unit}',
                        icon: Icons.inventory_2_outlined,
                      ),
                    ),
                    Container(width: 1, height: 32, color: const Color(0xFFE2E8F0)),
                    Expanded(
                      child: _buildSpecCol(
                        label: 'Target Budget',
                        value: req.targetPrice == null ? 'Competitive' : formatInr(req.targetPrice!),
                        icon: Icons.payments_outlined,
                      ),
                    ),
                    Container(width: 1, height: 32, color: const Color(0xFFE2E8F0)),
                    Expanded(
                      child: _buildSpecCol(
                        label: 'Delivery Target',
                        value: daysLeft > 0 ? '$daysLeft days left' : 'Immediate',
                        icon: Icons.calendar_month_outlined,
                        highlight: daysLeft <= 7,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Dynamic Status & Actions Footer (Matching Buyer UI Style)
              _buildActionFooter(context, mine, finalized, otherQuotesCount),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpecCol({
    required String label,
    required String value,
    required IconData icon,
    bool highlight = false,
  }) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 12, color: AppTheme.mutedSlate),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 10,
                color: AppTheme.mutedSlate,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.manrope(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: highlight ? AppTheme.statusDanger : AppTheme.navyHeader,
          ),
        ),
      ],
    );
  }

  Widget _buildActionFooter(
    BuildContext context,
    VendorQuotation? mine,
    bool finalized,
    int otherQuotesCount,
  ) {
    // 1. Requirement Finalized
    if (finalized) {
      final won = mine?.status == QuotationStatus.accepted;
      if (won) {
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(
            color: Color(0xFFECFDF5),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.emoji_events_rounded, size: 18, color: Color(0xFF059669)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Quotation Accepted! Purchase Order Created',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF065F46),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                height: 42,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: AppTheme.loginButtonGradient,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.deepTeal.withValues(alpha: 0.28),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: onViewOrders,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.local_shipping_outlined, size: 16, color: Colors.white),
                        const SizedBox(width: 6),
                        Text(
                          'View Order & Begin Processing',
                          style: GoogleFonts.manrope(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return Container(
        padding: const EdgeInsets.all(14),
        decoration: const BoxDecoration(
          color: Color(0xFFF8FAFC),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
        child: Row(
          children: [
            const Icon(Icons.lock_outline_rounded, size: 16, color: AppTheme.mutedSlate),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Tender Closed. Hospital selected another vendor.',
                style: GoogleFonts.manrope(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.mutedSlate,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // 2. Vendor Already Submitted Quotation
    if (mine != null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: const BoxDecoration(
          color: Color(0xFFEFF6FF),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.check_circle_rounded, size: 16, color: AppTheme.deepTeal),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Your Quote: ${mine.formattedTotalPrice} • ${mine.deliveryDays}d delivery • ${mine.warrantyMonths}m warranty',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.deepTeal,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 42,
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
                        onTap: onSubmitQuote,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.edit_note_rounded, size: 17, color: Colors.white),
                            const SizedBox(width: 6),
                            Text(
                              'Revise Quotation',
                              style: GoogleFonts.manrope(
                                fontSize: 12.5,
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
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => _openChat(context),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 42,
                    width: 42,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: const Icon(Icons.chat_bubble_outline_rounded, size: 18, color: AppTheme.deepTeal),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    // 3. Open Tender: Not Quoted Yet
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.groups_outlined, size: 15, color: Color(0xFF64748B)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  otherQuotesCount > 0
                      ? '$otherQuotesCount other supplier${otherQuotesCount == 1 ? '' : 's'} have submitted quotations'
                      : 'Be the first supplier to quote on this tender',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: AppTheme.loginButtonGradient,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.deepTeal.withValues(alpha: 0.28),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: onSubmitQuote,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.send_rounded, size: 15, color: Colors.white),
                          const SizedBox(width: 6),
                          Text(
                            'Submit Quotation',
                            style: GoogleFonts.manrope(
                              fontSize: 12.5,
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
              const SizedBox(width: 8),
              InkWell(
                onTap: () => _openChat(context),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: const Icon(Icons.chat_bubble_outline_rounded, size: 18, color: AppTheme.deepTeal),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Highlighted banner on the vendor home screen when orders are waiting for an action.
class OrderActionBanner extends StatelessWidget {
  final List<ProcurementOrder> orders;
  final VoidCallback onTap;

  const OrderActionBanner({super.key, required this.orders, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final newOrders = orders.where((o) => o.stage == OrderStage.placed).length;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.midnightNavy, AppTheme.deepTeal],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppTheme.medicalBlue.withValues(alpha: 0.28),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.local_shipping_rounded, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    newOrders > 0
                        ? '$newOrders new order${newOrders == 1 ? '' : 's'} waiting for approval'
                        : '${orders.length} active order${orders.length == 1 ? '' : 's'} in progress',
                    style: GoogleFonts.manrope(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Accept, process and dispatch equipment to meet hospital deadlines.',
                    style: GoogleFonts.manrope(
                      fontSize: 11.5,
                      height: 1.35,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 24),
          ],
        ),
      ),
    );
  }
}
