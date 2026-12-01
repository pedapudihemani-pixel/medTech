import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/procurement_order.dart';
import '../../models/requirement.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';

/// Final review before the buyer accepts a vendor's quotation and places the
/// purchase order. Pops with the created [ProcurementOrder].
class PlaceOrderSheet extends StatefulWidget {
  final ProcurementRequirement requirement;
  final VendorQuotation quotation;
  final AppState appState;

  const PlaceOrderSheet({
    super.key,
    required this.requirement,
    required this.quotation,
    required this.appState,
  });

  @override
  State<PlaceOrderSheet> createState() => _PlaceOrderSheetState();
}

class _PlaceOrderSheetState extends State<PlaceOrderSheet> {
  late final TextEditingController _address =
      TextEditingController(text: widget.requirement.deliveryLocation);
  final TextEditingController _po = TextEditingController();
  bool _agreed = false;
  bool _placing = false;

  @override
  void dispose() {
    _address.dispose();
    _po.dispose();
    super.dispose();
  }

  Future<void> _place() async {
    setState(() => _placing = true);
    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    final order = widget.appState.placeOrder(
      requirementId: widget.requirement.id,
      quotationId: widget.quotation.id,
      deliveryAddress: _address.text.trim().isEmpty ? widget.requirement.deliveryLocation : _address.text.trim(),
      poReference: _po.text,
    );
    Navigator.pop<ProcurementOrder?>(context, order);
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.quotation;
    final req = widget.requirement;

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.92),
      padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.of(context).viewInsets.bottom + 18),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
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
            const SizedBox(height: 16),
            Text('Review & place order', style: GoogleFonts.manrope(fontSize: 21, fontWeight: FontWeight.w800, color: AppTheme.inkTeal)),
            const SizedBox(height: 4),
            Text(
              'Your purchase order goes straight to the vendor for acceptance.',
              style: GoogleFonts.manrope(fontSize: 12.5, height: 1.4, color: AppTheme.mutedSlate),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.careTealLight.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.careTealBorder.withValues(alpha: 0.7)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(req.productName, style: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.inkTeal, height: 1.25)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.storefront_outlined, size: 14, color: AppTheme.careTealDark),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          '${q.vendorName} • ${q.vendorLocation}',
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.manrope(fontSize: 12, color: AppTheme.careTealDark, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 22),
                  _row('Quantity', '${q.quantity} ${req.unit}'),
                  _row('Unit price', formatInr(q.unitPrice)),
                  _row('Delivery time', '${q.deliveryDays} days'),
                  _row('Warranty', '${q.warrantyMonths} months'),
                  _row('Payment terms', q.paymentTerms),
                  const Divider(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Order total', style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.inkTeal)),
                      Text(formatInr(q.totalPrice), style: GoogleFonts.manrope(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.careTealDark)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _label('Delivery address'),
            const SizedBox(height: 8),
            TextField(
              controller: _address,
              maxLines: 2,
              style: GoogleFonts.manrope(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppTheme.inkTeal),
              decoration: _decoration(Icons.location_on_outlined, null),
            ),
            const SizedBox(height: 14),
            _label('PO reference (optional)'),
            const SizedBox(height: 8),
            TextField(
              controller: _po,
              style: GoogleFonts.manrope(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppTheme.inkTeal),
              decoration: _decoration(Icons.tag_rounded, 'e.g. MGH/RAD/2026/114'),
            ),
            const SizedBox(height: 14),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => setState(() => _agreed = !_agreed),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: Checkbox(
                      value: _agreed,
                      activeColor: AppTheme.careTeal,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      onChanged: (v) => setState(() => _agreed = v ?? false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'I accept this quotation and its price, delivery, warranty and payment terms.',
                      style: GoogleFonts.manrope(fontSize: 12.5, height: 1.4, color: AppTheme.mutedSlate),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Opacity(
              opacity: _agreed ? 1 : 0.55,
              child: SizedBox(
                height: 54,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppTheme.brandGradient,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: _agreed
                        ? [BoxShadow(color: AppTheme.careTeal.withValues(alpha: 0.32), blurRadius: 16, offset: const Offset(0, 6))]
                        : const [],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: (_agreed && !_placing) ? _place : null,
                      child: Center(
                        child: _placing
                            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2))
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 20),
                                  const SizedBox(width: 8),
                                  Text('Place Order', style: GoogleFonts.manrope(fontSize: 15.5, fontWeight: FontWeight.w800, color: Colors.white)),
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
    );
  }

  Widget _label(String text) =>
      Text(text, style: GoogleFonts.manrope(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.inkTeal));

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 104, child: Text(label, style: GoogleFonts.manrope(fontSize: 12.5, color: AppTheme.mutedSlate))),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.manrope(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.inkTeal, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _decoration(IconData icon, String? hint) {
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppTheme.borderGrey));
    return InputDecoration(
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      hintText: hint,
      hintStyle: GoogleFonts.manrope(fontSize: 13, color: AppTheme.lightSlate),
      prefixIcon: Icon(icon, size: 20, color: AppTheme.careTeal),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(borderSide: const BorderSide(color: AppTheme.careTeal, width: 2)),
    );
  }
}
