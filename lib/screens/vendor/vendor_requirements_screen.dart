import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/procurement_order.dart';
import '../../models/requirement.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/vendor_widgets.dart';
import '../orders/order_detail_screen.dart';
import 'submit_quotation_dialog.dart';

/// Vendor Opportunities Desk:
/// Lets medical equipment suppliers discover live hospital tenders, submit competitive quotations,
/// revise terms, communicate with procurement officers, and fulfill awarded orders.
class VendorRequirementsScreen extends StatefulWidget {
  final AppState appState;

  const VendorRequirementsScreen({super.key, required this.appState});

  @override
  State<VendorRequirementsScreen> createState() => _VendorRequirementsScreenState();
}

class _VendorRequirementsScreenState extends State<VendorRequirementsScreen> {
  // 0: All, 1: Open to Quote, 2: My Quotes, 3: Awarded, 4: Closed
  int _selectedFilterIndex = 0;

  AppState get _state => widget.appState;

  List<ProcurementRequirement> get _allRequirements => _state.requirements;

  int get _openCount => _allRequirements
      .where((r) => r.status != RequirementStatus.finalized && _state.myQuotationFor(r) == null)
      .length;

  int get _quotedCount => _allRequirements
      .where((r) => _state.myQuotationFor(r) != null && r.status != RequirementStatus.finalized)
      .length;

  int get _wonCount => _allRequirements
      .where((r) {
        final mine = _state.myQuotationFor(r);
        return mine != null && mine.status == QuotationStatus.accepted;
      })
      .length;

  int get _closedCount => _allRequirements
      .where((r) {
        final mine = _state.myQuotationFor(r);
        return r.status == RequirementStatus.finalized &&
            mine?.status != QuotationStatus.accepted;
      })
      .length;

  List<ProcurementRequirement> get _filteredList {
    switch (_selectedFilterIndex) {
      case 1:
        return _allRequirements
            .where((r) => r.status != RequirementStatus.finalized && _state.myQuotationFor(r) == null)
            .toList();
      case 2:
        return _allRequirements
            .where((r) => _state.myQuotationFor(r) != null && r.status != RequirementStatus.finalized)
            .toList();
      case 3:
        return _allRequirements
            .where((r) {
              final mine = _state.myQuotationFor(r);
              return mine != null && mine.status == QuotationStatus.accepted;
            })
            .toList();
      case 4:
        return _allRequirements
            .where((r) {
              final mine = _state.myQuotationFor(r);
              return r.status == RequirementStatus.finalized &&
                  mine?.status != QuotationStatus.accepted;
            })
            .toList();
      default:
        return _allRequirements;
    }
  }

  void _openOrderForRequirement(ProcurementRequirement req) {
    final mine = _state.myQuotationFor(req);
    ProcurementOrder? targetOrder;
    for (final o in _state.myOrders) {
      if (o.requirementId == req.id || (mine != null && o.quotationId == mine.id)) {
        targetOrder = o;
        break;
      }
    }
    if (targetOrder == null) {
      for (final o in _state.orders) {
        if (o.requirementId == req.id || (mine != null && o.quotationId == mine.id)) {
          targetOrder = o;
          break;
        }
      }
    }

    if (targetOrder != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => OrderDetailScreen(
            appState: _state,
            orderId: targetOrder!.id,
            initialOrder: targetOrder,
          ),
        ),
      );
    } else {
      _state.showHubTab(1);
    }
  }

  void _openSubmitQuote(ProcurementRequirement req) {
    final existing = _state.myQuotationFor(req);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SubmitQuotationDialog(
        requirement: req,
        appState: _state,
        existingQuotation: existing,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = _filteredList;
    final total = _allRequirements.length;

    return Scaffold(
      backgroundColor: AppTheme.lightBg,
      body: CustomScrollView(
        slivers: [
          // 1. Pipeline Filter Tabs (Directly on lightBg, No white background card, aligned to 16px, identical to Buyer UI)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 6),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _buildFilterPill(0, 'All Tenders ($total)'),
                    _buildFilterPill(1, 'Open to Quote ($_openCount)', hasAlert: _openCount > 0),
                    _buildFilterPill(2, 'My Quotes ($_quotedCount)'),
                    _buildFilterPill(3, 'Awarded ($_wonCount)'),
                    _buildFilterPill(4, 'Closed ($_closedCount)'),
                  ],
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 6)),

          // 2. Vendor Opportunity Cards List or Empty State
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
                  (context, index) => VendorRfqCard(
                    requirement: list[index],
                    appState: _state,
                    onSubmitQuote: () => _openSubmitQuote(list[index]),
                    onViewOrders: () => _openOrderForRequirement(list[index]),
                  ),
                  childCount: list.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterPill(int index, String label, {bool hasAlert = false}) {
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
                if (hasAlert && !selected) ...[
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
              'No Tenders in this Filter',
              style: GoogleFonts.manrope(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.navyHeader,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'New hospital requirements and inquiries will show up here for you to bid on.',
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
}
