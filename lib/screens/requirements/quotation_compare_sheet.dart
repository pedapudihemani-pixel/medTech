import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/procurement_order.dart';
import '../../models/requirement.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../orders/order_detail_screen.dart';
import '../orders/place_order_sheet.dart';

/// Side-by-side comparison of vendor quotations. The buyer selects one vendor
/// and continues to [PlaceOrderSheet] to place the purchase order.
class QuotationCompareSheet extends StatelessWidget {
  final String requirementId;
  final AppState appState;
  final VoidCallback onNavigateToChat;

  const QuotationCompareSheet({
    super.key,
    required this.requirementId,
    required this.appState,
    required this.onNavigateToChat,
  });

  Future<void> _selectVendor(BuildContext context, ProcurementRequirement req, VendorQuotation quote) async {
    final navigator = Navigator.of(context);
    final order = await showModalBottomSheet<ProcurementOrder?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PlaceOrderSheet(requirement: req, quotation: quote, appState: appState),
    );
    if (order == null) return;
    navigator.pop(); // close the comparison sheet
    navigator.push(MaterialPageRoute<void>(
      builder: (_) => OrderDetailScreen(
        appState: appState,
        orderId: order.id,
        initialOrder: order,
      ),
    ));
  }

  void _trackOrder(BuildContext context, VendorQuotation quote) {
    final order = appState.orderForQuotation(quote.id);
    if (order == null) return;
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.push(MaterialPageRoute<void>(
      builder: (_) => OrderDetailScreen(
        appState: appState,
        orderId: order.id,
        initialOrder: order,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final req = appState.requirements.firstWhere((r) => r.id == requirementId);
        final quotes = [...req.quotations]..sort((a, b) => a.totalPrice.compareTo(b.totalPrice));

        final lowestPrice = quotes.isEmpty ? null : quotes.first.id;
        final fastest = quotes.isEmpty ? null : (quotes.toList()..sort((a, b) => a.deliveryDays.compareTo(b.deliveryDays))).first.id;
        final bestWarranty = quotes.isEmpty ? null : (quotes.toList()..sort((a, b) => b.warrantyMonths.compareTo(a.warrantyMonths))).first.id;

        return Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.92),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: AppTheme.borderSubtle, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Compare quotations', style: GoogleFonts.manrope(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.inkTeal)),
                        const SizedBox(height: 2),
                        Text(
                          '${req.productName} • ${req.quantity} ${req.unit}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.manrope(fontSize: 12, color: AppTheme.mutedSlate),
                        ),
                      ],
                    ),
                  ),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, size: 22)),
                ],
              ),
              const Divider(height: 22),
              if (quotes.isEmpty)
                _waiting()
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: quotes.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, i) {
                      final q = quotes[i];
                      return _quoteCard(
                        context,
                        req,
                        q,
                        tags: [
                          if (q.id == lowestPrice && quotes.length > 1) 'Lowest price',
                          if (q.id == fastest && quotes.length > 1) 'Fastest delivery',
                          if (q.id == bestWarranty && quotes.length > 1) 'Longest warranty',
                        ],
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _waiting() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(color: AppTheme.careTealLight, shape: BoxShape.circle),
            child: const Icon(Icons.hourglass_empty_rounded, size: 32, color: AppTheme.careTeal),
          ),
          const SizedBox(height: 14),
          Text('Waiting for vendor quotations', style: GoogleFonts.manrope(fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.inkTeal)),
          const SizedBox(height: 4),
          Text(
            'Vendors have been notified. Quotations will appear here as they arrive.',
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(fontSize: 12.5, color: AppTheme.mutedSlate),
          ),
        ],
      ),
    );
  }

  Widget _quoteCard(BuildContext context, ProcurementRequirement req, VendorQuotation q, {required List<String> tags}) {
    final accepted = q.status == QuotationStatus.accepted;
    final rejected = q.status == QuotationStatus.rejected;
    final finalized = req.status == RequirementStatus.finalized;

    return Opacity(
      opacity: rejected ? 0.6 : 1,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: accepted ? AppTheme.careTealLight.withValues(alpha: 0.55) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: accepted ? AppTheme.careTeal : AppTheme.borderGrey, width: accepted ? 2 : 1.2),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (tags.isNotEmpty) ...[
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [for (final t in tags) _tag(t)],
              ),
              const SizedBox(height: 10),
            ],
            Row(
              children: [
                Flexible(
                  child: Text(
                    q.vendorName,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.inkTeal),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.verified, size: 16, color: AppTheme.careTeal),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(Icons.star_rounded, size: 14, color: Color(0xFFF59E0B)),
                const SizedBox(width: 2),
                Flexible(
                  child: Text(
                    '${q.vendorRating} • ${q.vendorLocation}',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(fontSize: 11.5, color: AppTheme.mutedSlate),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(q.formattedTotalPrice, style: GoogleFonts.manrope(fontSize: 24, fontWeight: FontWeight.w900, color: AppTheme.careTealDark)),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '${q.formattedUnitPrice} per unit × ${q.quantity}',
                    style: GoogleFonts.manrope(fontSize: 11, color: AppTheme.mutedSlate),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: accepted ? Colors.white : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(child: _metric(Icons.local_shipping_outlined, 'Delivery', '${q.deliveryDays} days')),
                  Container(width: 1, height: 30, color: AppTheme.borderGrey),
                  Expanded(child: _metric(Icons.verified_user_outlined, 'Warranty', '${q.warrantyMonths} months')),
                  Container(width: 1, height: 30, color: AppTheme.borderGrey),
                  Expanded(child: _metric(Icons.star_outline_rounded, 'Rating', '${q.vendorRating}')),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.payments_outlined, size: 15, color: AppTheme.mutedSlate),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    q.paymentTerms,
                    style: GoogleFonts.manrope(fontSize: 12, height: 1.4, fontWeight: FontWeight.w600, color: AppTheme.inkTeal),
                  ),
                ),
              ],
            ),
            if (q.additionalNotes.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                q.additionalNotes,
                style: GoogleFonts.manrope(fontSize: 11.5, height: 1.4, color: AppTheme.mutedSlate),
              ),
            ],
            const SizedBox(height: 14),
            if (accepted)
              SizedBox(
                height: 46,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.careTeal,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  onPressed: () => _trackOrder(context, q),
                  icon: const Icon(Icons.local_shipping_rounded, size: 18),
                  label: Text('Order placed • Track order', style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w800)),
                ),
              )
            else if (rejected || finalized)
              Center(
                child: Text('Not selected', style: GoogleFonts.manrope(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.lightSlate)),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.careTealDark,
                        side: const BorderSide(color: AppTheme.careTeal),
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      onPressed: onNavigateToChat,
                      icon: const Icon(Icons.forum_outlined, size: 17),
                      label: Text('Chat', style: GoogleFonts.manrope(fontSize: 12.5, fontWeight: FontWeight.w800)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.careTeal,
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      onPressed: () => _selectVendor(context, req, q),
                      icon: const Icon(Icons.check_circle_outline_rounded, size: 17),
                      label: Text('Place Order', maxLines: 1, style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _tag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.emoji_events_outlined, size: 12, color: Color(0xFF059669)),
          const SizedBox(width: 4),
          Text(text, style: GoogleFonts.manrope(fontSize: 10.5, fontWeight: FontWeight.w800, color: const Color(0xFF059669))),
        ],
      ),
    );
  }

  Widget _metric(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 17, color: AppTheme.careTeal),
        const SizedBox(height: 3),
        Text(label, style: GoogleFonts.manrope(fontSize: 10.5, color: AppTheme.mutedSlate)),
        Text(value, style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.inkTeal)),
      ],
    );
  }
}
