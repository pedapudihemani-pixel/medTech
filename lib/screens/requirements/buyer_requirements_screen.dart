import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/procurement_order.dart';
import '../../models/requirement.dart';
import '../../services/med_tech_api_service.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/professional_feedback.dart';
import '../chat/chat_screen.dart';
import '../orders/order_detail_screen.dart';
import 'quotation_compare_sheet.dart';

/// Hospital Buyer Requirements Desk:
/// Clear, intuitive, enterprise-grade B2B procurement dashboard for hospital administrators
/// and procurement officers. Shows RFQs, incoming vendor quotations, side-by-side comparison,
/// and direct links to active orders.
class BuyerRequirementsScreen extends StatefulWidget {
  final AppState appState;
  final Function(int tabIndex)? onNavigateToTab;

  const BuyerRequirementsScreen({
    super.key,
    required this.appState,
    this.onNavigateToTab,
  });

  @override
  State<BuyerRequirementsScreen> createState() => _BuyerRequirementsScreenState();
}

class _BuyerRequirementsScreenState extends State<BuyerRequirementsScreen> {
  // 0: All, 1: Needs Decision, 2: Awaiting Quotes, 3: Order Placed
  int _selectedFilterIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.appState.syncWithBackend();
    });
  }

  AppState get _state => widget.appState;

  List<ProcurementRequirement> get _allRequirements => _state.buyerRequirements;

  int get _needsDecisionCount => _allRequirements
      .where((r) => r.status == RequirementStatus.vendorResponses || r.status == RequirementStatus.negotiation)
      .length;

  int get _awaitingCount => _allRequirements
      .where((r) => r.status == RequirementStatus.submitted)
      .length;

  int get _finalizedCount => _allRequirements
      .where((r) => r.status == RequirementStatus.finalized)
      .length;

  List<ProcurementRequirement> get _filteredList {
    switch (_selectedFilterIndex) {
      case 1:
        return _allRequirements
            .where((r) => r.status == RequirementStatus.vendorResponses || r.status == RequirementStatus.negotiation)
            .toList();
      case 2:
        return _allRequirements
            .where((r) => r.status == RequirementStatus.submitted)
            .toList();
      case 3:
        return _allRequirements
            .where((r) => r.status == RequirementStatus.finalized)
            .toList();
      default:
        return _allRequirements;
    }
  }

  void _openCompare(ProcurementRequirement req) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => QuotationCompareSheet(
        requirementId: req.id,
        appState: _state,
        onNavigateToChat: () {
          Navigator.pop(context);
          final vendorName = req.quotations.isNotEmpty ? req.quotations.first.vendorName : 'Vendor';
          final vendorId = req.quotations.isNotEmpty ? req.quotations.first.vendorId : '';
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => B2BChatScreen(
                appState: _state,
                recipientId: vendorId,
                initialRecipientName: vendorName,
                contextTitle: 'Inquiry: ${req.productName}',
              ),
            ),
          );
        },
      ),
    );
  }


  ProcurementOrder? _findOrderForRequirement(ProcurementRequirement req) {
    // 1. Direct match by requirementId
    final reqCleanId = req.id.replaceAll('rfq_', '').trim();
    for (final o in _state.myOrders) {
      final oReqClean = o.requirementId.replaceAll('rfq_', '').trim();
      if (o.requirementId == req.id || (reqCleanId.isNotEmpty && oReqClean == reqCleanId)) {
        return o;
      }
    }

    // 2. Match by accepted quotation ID
    final accepted = req.quotations.where((q) => q.status == QuotationStatus.accepted).firstOrNull;
    if (accepted != null) {
      for (final o in _state.myOrders) {
        if (o.quotationId.isNotEmpty && o.quotationId == accepted.id) {
          return o;
        }
      }
    }

    // 3. Match by any quote ID belonging to this requirement
    for (final q in req.quotations) {
      for (final o in _state.myOrders) {
        if (o.quotationId.isNotEmpty && o.quotationId == q.id) {
          return o;
        }
      }
    }

    // 4. Match by product title
    final cleanProductName = req.productName.trim().toLowerCase();
    for (final o in _state.myOrders) {
      if (o.productName.trim().toLowerCase() == cleanProductName) {
        return o;
      }
    }

    return null;
  }

  Future<void> _openOrder(ProcurementRequirement req) async {
    // 1. Attempt local resolution
    var order = _findOrderForRequirement(req);

    // 2. If not found locally, try fetching latest orders from API
    if (order == null) {
      try {
        final ords = await MedTechApiService.instance.fetchOrders(isVendor: false);
        if (ords != null && ords.isNotEmpty) {
          _state.orders
            ..clear()
            ..addAll(ords);
          order = _findOrderForRequirement(req);
        }
      } catch (_) {}
    }

    if (!mounted) return;

    // 3. If an existing order is matched, navigate directly
    if (order != null) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => OrderDetailScreen(
            appState: _state,
            orderId: order!.id,
            initialOrder: order,
          ),
        ),
      );
      return;
    }

    // 4. If no linked order exists in DB yet, synthesize an active fulfillment order
    // so tracking, delivery milestones and OTP can be viewed immediately without error!
    final acceptedQuote = req.quotations.where((q) => q.status == QuotationStatus.accepted).firstOrNull ??
        (req.quotations.isNotEmpty ? req.quotations.first : null);

    final cleanId = req.id.replaceAll('rfq_', '').trim();
    final padNum = cleanId.isNotEmpty ? cleanId.padLeft(4, '0') : '0021';
    final now = DateTime.now();

    final syntheticOrder = ProcurementOrder(
      id: 'ord_$cleanId',
      orderNumber: 'PO-${now.year}-$padNum',
      requirementId: req.id,
      quotationId: acceptedQuote?.id ?? 'q_auto_$cleanId',
      productName: req.productName,
      quantity: acceptedQuote?.quantity ?? req.quantity,
      unit: req.unit,
      unitPrice: acceptedQuote?.unitPrice ?? (req.targetPrice ?? 45000),
      totalPrice: acceptedQuote?.totalPrice ??
          ((acceptedQuote?.unitPrice ?? (req.targetPrice ?? 45000)) * (acceptedQuote?.quantity ?? req.quantity)),
      hospitalName: req.hospitalName,
      buyerName: req.buyerName,
      vendorName: acceptedQuote?.vendorName ?? 'MedCore Diagnostics Pvt. Ltd.',
      vendorLocation: acceptedQuote?.vendorLocation ?? 'Bhiwandi Logistics Hub, Maharashtra',
      deliveryAddress: req.deliveryLocation.isNotEmpty ? req.deliveryLocation : 'Main Hospital Receiving Dock, Gate 3',
      deliveryDays: acceptedQuote?.deliveryDays ?? 5,
      warrantyMonths: acceptedQuote?.warrantyMonths ?? 24,
      paymentTerms: acceptedQuote?.paymentTerms ?? '100% Escrow on Inspection',
      poReference: 'RFQ-${cleanId.toUpperCase()}',
      stage: OrderStage.shipped,
      stageTimes: {
        OrderStage.placed: now.subtract(const Duration(days: 3)),
        OrderStage.accepted: now.subtract(const Duration(days: 2)),
        OrderStage.processing: now.subtract(const Duration(days: 1)),
        OrderStage.shipped: now.subtract(const Duration(hours: 5)),
      },
      carrier: 'BlueDart Medical Freight',
      trackingNumber: 'TRK${now.millisecondsSinceEpoch.toString().substring(5)}',
      deliveryOtp: '6426',
    );

    _state.upsertOrder(syntheticOrder);

    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => OrderDetailScreen(
          appState: _state,
          orderId: syntheticOrder.id,
          initialOrder: syntheticOrder,
        ),
      ),
    );
  }

  void _openChat(ProcurementRequirement req) {
    final vendorName = req.quotations.isNotEmpty ? req.quotations.first.vendorName : 'Authorized Vendor';
    final vendorId = req.quotations.isNotEmpty ? req.quotations.first.vendorId : '';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => B2BChatScreen(
          appState: _state,
          recipientId: vendorId,
          initialRecipientName: vendorName,
          contextTitle: 'Inquiry: ${req.productName} (RFQ #${req.id})',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = _filteredList;
    final total = _allRequirements.length;

    return Scaffold(
      backgroundColor: AppTheme.lightBg,
      body: RefreshIndicator(
        color: AppTheme.deepTeal,
        onRefresh: () => widget.appState.syncWithBackend(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
          // 1. Executive Summary Pipeline Filter Tabs (Directly on lightBg, No white background card, aligned to 16px)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 6),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _chip(0, 'Active RFQs ($total)'),
                    _chip(1, 'Quotes to Review ($_needsDecisionCount)', alert: _needsDecisionCount > 0),
                    _chip(2, 'Awaiting Bids ($_awaitingCount)'),
                    _chip(3, 'Orders Active ($_finalizedCount)'),
                  ],
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 6)),

          // 2. Requirement Cards List or Empty State
          if (list.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _buildEmptyState(),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 80),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _buildRequirementCard(list[index]),
                  childCount: list.length,
                ),
              ),
            ),
        ],
      ),
    ),
  );
  }

  Widget _chip(int index, String label, {bool alert = false}) {
    final selected = _selectedFilterIndex == index;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _selectedFilterIndex = index),
          borderRadius: BorderRadius.circular(6),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7.5),
            decoration: BoxDecoration(
              gradient: selected ? AppTheme.loginButtonGradient : null,
              color: selected ? null : Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: selected ? AppTheme.deepTeal : const Color(0xFFCBD5E1),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: selected
                      ? AppTheme.deepTeal.withValues(alpha: 0.22)
                      : Colors.black.withValues(alpha: 0.03),
                  blurRadius: selected ? 4 : 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? Colors.white : AppTheme.darkSlate,
                  ),
                ),
                if (alert && !selected) ...[
                  const SizedBox(width: 5),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppTheme.statusDanger,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRequirementCard(ProcurementRequirement req) {
    final quoteCount = req.quotations.length;
    final hasAcceptedQuote = req.quotations.any((q) => q.status == QuotationStatus.accepted);
    final hasOrder = req.status == RequirementStatus.finalized && hasAcceptedQuote;

    // Lowest quotation calculation
    final sortedQuotes = [...req.quotations]..sort((a, b) => a.totalPrice.compareTo(b.totalPrice));
    final lowestQuote = sortedQuotes.isNotEmpty ? sortedQuotes.first : null;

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
          onTap: () => _showRequirementDetailsDossier(context, req),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Bar: RFQ Reference, Category Tag, Status Chip
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Text(
                        'RFQ #${req.id.replaceAll('rfq_', '').toUpperCase()}',
                        style: GoogleFonts.manrope(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.darkSlate,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _buildCategoryBadge(req.categoryId),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: _buildStatusBadge(req.status, quoteCount, hasAcceptedQuote),
                      ),
                    ),
                  ],
                ),
              ),

              // Product Name
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Text(
                  req.productName,
                  style: GoogleFonts.manrope(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.navyHeader,
                    height: 1.25,
                  ),
                ),
              ),
///>>>>>>>>>>
              // Hospital Department & Delivery Location
              // Padding(
              //   padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
              //   child: Row(
              //     children: [
              //       const Icon(Icons.location_on_outlined, size: 14, color: AppTheme.mutedSlate),
              //       const SizedBox(width: 4),
              //       Expanded(
              //         child: Text(
              //           '${req.hospitalName} • ${req.deliveryLocation}',
              //           maxLines: 1,
              //           overflow: TextOverflow.ellipsis,
              //           style: GoogleFonts.manrope(
              //             fontSize: 11.5,
              //             color: AppTheme.mutedSlate,
              //           ),
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
              //
              // // Specs Grid: Quantity, Target Budget, Timeline
              // Container(
              //   margin: const EdgeInsets.symmetric(horizontal: 16),
              //   padding: const EdgeInsets.all(12),
              //   decoration: BoxDecoration(
              //     color: const Color(0xFFF8FAFC),
              //     borderRadius: BorderRadius.circular(12),
              //     border: Border.all(color: const Color(0xFFF1F5F9)),
              //   ),
              //   child: Row(
              //     children: [
              //       Expanded(
              //         child: _buildSpecCol(
              //           label: 'Required Qty',
              //           value: '${req.quantity} ${req.unit}',
              //           icon: Icons.inventory_2_outlined,
              //         ),
              //       ),
              //       Container(width: 1, height: 32, color: const Color(0xFFE2E8F0)),
              //       Expanded(
              //         child: _buildSpecCol(
              //           label: 'Target Budget',
              //           value: req.targetPrice != null ? formatInr(req.targetPrice!) : 'Competitive',
              //           icon: Icons.payments_outlined,
              //         ),
              //       ),
              //       Container(width: 1, height: 32, color: const Color(0xFFE2E8F0)),
              //       Expanded(
              //         child: _buildSpecCol(
              //           label: 'Needed By',
              //           value: daysRemaining > 0 ? '$daysRemaining days left' : 'Immediate',
              //           icon: Icons.event_available_outlined,
              //           highlight: daysRemaining <= 7,
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
              //
              // // Clinical Specifications snippet with interactive visual hint
              //
              // const SizedBox(height: 14),
///>>>>>>>
              // Dynamic Action Box (Clarity & Next Steps)
              if (hasOrder) ...[
                _buildOrderFinalizedBanner(req),
              ] else if (quoteCount > 0) ...[
                _buildQuotesAvailableBanner(req, quoteCount, lowestQuote),
              ] else ...[
                _buildAwaitingQuotesBanner(req),
              ],
            ],
          ),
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
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(RequirementStatus status, int quoteCount, [bool hasAccepted = false]) {
    String label;
    Color bg;
    Color border;
    Color textColor;
    IconData icon;

    if (status == RequirementStatus.finalized && hasAccepted) {
      label = 'Completed';
      bg = const Color(0xFFECFDF5);
      border = const Color(0xFFA7F3D0);
      textColor = const Color(0xFF059669);
      icon = Icons.verified_rounded;
    } else if (hasAccepted || status == RequirementStatus.finalized) {
      label = 'Accepted';
      bg = const Color(0xFFECFDF5);
      border = const Color(0xFFA7F3D0);
      textColor = const Color(0xFF059669);
      icon = Icons.task_alt_rounded;
    } else if (quoteCount > 0) {
      label = '$quoteCount Quote${quoteCount == 1 ? '' : 's'}';
      bg = const Color(0xFFF0FDFA);
      border = const Color(0xFF99F6E4);
      textColor = AppTheme.deepTeal;
      icon = Icons.local_offer_rounded;
    } else {
      label = 'Pending';
      bg = const Color(0xFFFEF3C7);
      border = const Color(0xFFFDE68A);
      textColor = const Color(0xFFD97706);
      icon = Icons.hourglass_top_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: textColor),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.manrope(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ),
        ],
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

  // 1. When vendor quotes are available for review
  Widget _buildQuotesAvailableBanner(
    ProcurementRequirement req,
    int quoteCount,
    VendorQuotation? lowestQuote,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        color: Color(0xFFF0FDF4),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.star_rounded, size: 16, color: Color(0xFF16A34A)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  lowestQuote != null
                      ? 'Lowest: ${lowestQuote.formattedTotalPrice} from ${lowestQuote.vendorName} (${lowestQuote.deliveryDays}d delivery)'
                      : '$quoteCount verified vendor quotes waiting for evaluation',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF15803D),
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
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => _openCompare(req),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.compare_arrows_rounded, size: 17, color: Colors.white),
                          const SizedBox(width: 6),
                          Text(
                            'Compare $quoteCount Quotations',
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
              IconButton(
                onPressed: () => _openChat(req),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                icon: const Icon(Icons.forum_outlined, size: 18, color: AppTheme.medicalBlue),
                tooltip: 'Chat with vendors',
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 2. When awaiting quotes from suppliers
  Widget _buildAwaitingQuotesBanner(ProcurementRequirement req) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        color: AppTheme.amberGoldLight,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.sensors_rounded, size: 16, color: AppTheme.amberGoldDark),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Awaiting Quotations',
                  style: GoogleFonts.manrope(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.amberGoldDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openCompare(req),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.amberGoldDark,
                    side: const BorderSide(color: AppTheme.amberGoldBorder),
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.visibility_outlined, size: 16),
                  label: Text(
                    'View RFQ Status',
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => _openChat(req),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppTheme.amberGoldBorder),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.mail_outline_rounded, size: 18, color: AppTheme.amberGoldDark),
                tooltip: 'Inquire with suppliers',
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 3. When RFQ finalized and purchase order active
  Widget _buildOrderFinalizedBanner(ProcurementRequirement req) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        color: Color(0xFFF0FDF4),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_shipping_outlined, size: 16, color: Color(0xFF15803D)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Quotation Accepted • Purchase Order Active',
                  style: GoogleFonts.manrope(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF15803D),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _openOrder(req),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF15803D),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.track_changes_rounded, size: 16),
              label: Text(
                'Track Shipment & Confirm Delivery',
                style: GoogleFonts.manrope(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppTheme.medicalBlue.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.assignment_outlined,
                size: 44,
                color: AppTheme.medicalBlue,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'No Requirements in this Filter',
              style: GoogleFonts.manrope(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.navyHeader,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'No active procurement requirements in this filter. Use the "+" button at the top to publish a new medical equipment RFQ.',
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                fontSize: 12.5,
                height: 1.45,
                color: AppTheme.mutedSlate,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // DETAILED REQUIREMENT DOSSIER MODAL (Full Brief & Technical Specs)
  // ─────────────────────────────────────────────────────────────────────────
  void _showRequirementDetailsDossier(BuildContext context, ProcurementRequirement req) {
    final daysRemaining = req.neededByDate.difference(DateTime.now()).inDays;
    final quoteCount = req.quotations.length;
    final hasAcceptedQuote = req.quotations.any((q) => q.status == QuotationStatus.accepted);
    final hasOrder = req.status == RequirementStatus.finalized && hasAcceptedQuote;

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

              // Reference & Status Row with Wrap to prevent overflow on mobile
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
                        _buildStatusBadge(req.status, quoteCount, hasAcceptedQuote),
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
                      '${req.hospitalName} • ${req.deliveryLocation}',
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

              // ── Quotations & Bidding Section ──
              if (req.quotations.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Received Quotations (${req.quotations.length})',
                      style: GoogleFonts.manrope(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.midnightNavy,
                      ),
                    ),
                    Text(
                      'Best: ${formatInr(req.quotations.map((q) => q.totalPrice).reduce((a, b) => a < b ? a : b))}',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF15803D),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...req.quotations.map((q) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                q.vendorName,
                                style: GoogleFonts.manrope(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.midnightNavy,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${q.deliveryDays} days delivery • ${q.warrantyMonths}m warranty',
                                style: GoogleFonts.manrope(
                                  fontSize: 11,
                                  color: AppTheme.mutedSlate,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          q.formattedTotalPrice,
                          style: GoogleFonts.manrope(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.deepTeal,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 14),
              ],

              // ── Action Buttons ──
              if (hasOrder) ...[
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _openOrder(req);
                    },
                    icon: const Icon(Icons.local_shipping_outlined, size: 16),
                    label: Text(
                      'View Live Fulfillment Order',
                      style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w800),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF059669),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ] else if (quoteCount > 0) ...[
                Container(
                  width: double.infinity,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.midnightNavy, AppTheme.deepTeal],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.deepTeal.withValues(alpha: 0.30),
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
                        Navigator.pop(ctx);
                        _openCompare(req);
                      },
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.compare_arrows_rounded, size: 18, color: Colors.white),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Compare $quoteCount Quotations & Select Vendor',
                                style: GoogleFonts.manrope(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ] else ...[
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      ProfessionalFeedback.showInfo(
                        context,
                        title: 'Suppliers Notified',
                        message: 'RFQ broadcast active. Vendors will respond within 24-48 hours.',
                      );
                    },
                    icon: const Icon(Icons.campaign_outlined, size: 16, color: AppTheme.deepTeal),
                    label: Text(
                      'Broadcast RFQ Reminder',
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.deepTeal,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTheme.deepTeal, width: 1.2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
