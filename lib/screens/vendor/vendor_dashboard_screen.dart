import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/requirement.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/vendor_widgets.dart';
import 'submit_quotation_dialog.dart';

/// Vendor home: pipeline KPIs, orders needing action and new hospital requirements.
class VendorDashboardScreen extends StatefulWidget {
  final AppState appState;
  final Function(int tabIndex) onNavigateToTab;

  const VendorDashboardScreen({
    super.key,
    required this.appState,
    required this.onNavigateToTab,
  });

  @override
  State<VendorDashboardScreen> createState() => _VendorDashboardScreenState();
}

class _VendorDashboardScreenState extends State<VendorDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.appState.syncWithBackend();
    });
  }

  void _openRequirements() {
    widget.appState.showHubTab(0);
    widget.onNavigateToTab(1);
  }

  void _openOrders() {
    widget.appState.showHubTab(1);
    widget.onNavigateToTab(1);
  }

  void _openSubmitQuote(BuildContext context, ProcurementRequirement req) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SubmitQuotationDialog(requirement: req, appState: widget.appState),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final requirements = appState.requirements;
    final open = requirements.where((r) => r.status != RequirementStatus.finalized && appState.myQuotationFor(r) == null).toList();
    final quoted = requirements.where((r) => appState.myQuotationFor(r) != null).length;
    final orders = appState.myOrders;
    final actionable = orders.where(appState.needsMyAction).toList();
    final kpis = appState.vendorKpis;
    final newRequestsCount = kpis['newRequests'] ?? open.length;
    final quotationsSentCount = kpis['quotationsSent'] ?? quoted;
    final activeOrdersCount = kpis['activeOrders'] ?? orders.where((o) => !o.isClosed).length;
    final myProductsCount = kpis['myProducts'] ?? appState.vendorProducts.length;

    return Scaffold(
      backgroundColor: AppTheme.lightBg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, ${appState.currentUser?.name.split(' ').first ?? 'there'}',
              style: GoogleFonts.manrope(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.midnightNavy),
            ),
            const SizedBox(height: 2),
            Text(
              appState.currentUser?.organisation ?? '',
              style: GoogleFonts.manrope(fontSize: 12.5, color: AppTheme.mutedSlate, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 18),
            if (actionable.isNotEmpty) ...[
              OrderActionBanner(orders: actionable, onTap: _openOrders),
              const SizedBox(height: 18),
            ],
            Row(
              children: [
                Expanded(child: _kpi('New Requests', '$newRequestsCount', 'Open for quotation', Icons.assignment_outlined, AppTheme.careTealLight, AppTheme.deepTeal, _openRequirements)),
                const SizedBox(width: 12),
                Expanded(child: _kpi('Quotations Sent', '$quotationsSentCount', 'Awaiting decision', Icons.request_quote_outlined, const Color(0xFFEFF6FF), AppTheme.medicalBlue, _openRequirements)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _kpi('Active Orders', '$activeOrdersCount', 'In fulfilment', Icons.local_shipping_outlined, const Color(0xFFECFDF5), const Color(0xFF059669), _openOrders)),
                const SizedBox(width: 12),
                Expanded(child: _kpi('My Products', '$myProductsCount', 'Listed in catalogue', Icons.inventory_2_outlined, const Color(0xFFFEF3C7), const Color(0xFFD97706), () => widget.onNavigateToTab(2))),
              ],
            ),
            const SizedBox(height: 26),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Hospital Requirements', style: GoogleFonts.manrope(fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.midnightNavy)),
                TextButton(
                  onPressed: _openRequirements,
                  child: Text('View all', style: GoogleFonts.manrope(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppTheme.deepTeal)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (open.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  'You are all caught up. New requirements will appear here.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.manrope(fontSize: 12.5, color: AppTheme.mutedSlate),
                ),
              )
            else
              ...open.take(4).map(
                    (req) => VendorRfqCard(
                      requirement: req,
                      appState: appState,
                      onSubmitQuote: () => _openSubmitQuote(context, req),
                      onViewOrders: _openOrders,
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _kpi(String title, String value, String subtitle, IconData icon, Color iconBg, Color iconColor, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.mutedSlate),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(10)),
                  child: Icon(icon, size: 16, color: iconColor),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(value, style: GoogleFonts.manrope(fontSize: 24, fontWeight: FontWeight.w900, color: AppTheme.midnightNavy)),
            Text(subtitle, style: GoogleFonts.manrope(fontSize: 10.5, color: AppTheme.lightSlate)),
          ],
        ),
      ),
    );
  }
}
