import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/requirement.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/professional_feedback.dart';

class SubmitQuotationDialog extends StatefulWidget {
  final ProcurementRequirement requirement;
  final AppState appState;
  final VendorQuotation? existingQuotation;

  const SubmitQuotationDialog({
    super.key,
    required this.requirement,
    required this.appState,
    this.existingQuotation,
  });

  @override
  State<SubmitQuotationDialog> createState() => _SubmitQuotationDialogState();
}

class _SubmitQuotationDialogState extends State<SubmitQuotationDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _unitPriceController;
  late TextEditingController _deliveryDaysController;
  late TextEditingController _warrantyController;
  late TextEditingController _termsController;
  late TextEditingController _notesController;
  bool _isSubmitting = false;

  bool get _isEdit => widget.existingQuotation != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingQuotation;
    final defaultPrice = existing != null && existing.unitPrice > 0
        ? existing.unitPrice.toStringAsFixed(0)
        : (widget.requirement.targetPrice != null && widget.requirement.targetPrice! > 0
            ? (widget.requirement.targetPrice! / widget.requirement.quantity).round().toString()
            : '');

    _unitPriceController = TextEditingController(text: defaultPrice);
    _deliveryDaysController = TextEditingController(
      text: existing != null && existing.deliveryDays > 0 ? '${existing.deliveryDays}' : '',
    );
    _warrantyController = TextEditingController(
      text: existing != null && existing.warrantyMonths > 0 ? '${existing.warrantyMonths}' : '',
    );
    _termsController = TextEditingController(
      text: existing != null && existing.paymentTerms.isNotEmpty ? existing.paymentTerms : '',
    );
    _notesController = TextEditingController(
      text: existing != null && existing.additionalNotes.isNotEmpty ? existing.additionalNotes : '',
    );
  }

  @override
  void dispose() {
    _unitPriceController.dispose();
    _deliveryDaysController.dispose();
    _warrantyController.dispose();
    _termsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _sendQuotation() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final unitPrice = double.tryParse(_unitPriceController.text.trim()) ?? 0.0;
    final total = unitPrice * widget.requirement.quantity;

    final quote = VendorQuotation(
      id: widget.existingQuotation?.id ?? 'quote_${DateTime.now().millisecondsSinceEpoch}',
      requirementId: widget.requirement.id,
      vendorId: widget.appState.currentUser?.id ?? '',
      vendorName: widget.appState.currentUser?.companyName ?? widget.appState.currentUser?.name ?? 'Authorized Vendor',
      vendorRating: 4.9,
      vendorLocation: widget.appState.currentUser?.address ?? 'India',
      unitPrice: unitPrice,
      quantity: widget.requirement.quantity,
      totalPrice: total,
      deliveryDays: int.tryParse(_deliveryDaysController.text.trim()) ?? 7,
      warrantyMonths: int.tryParse(_warrantyController.text.trim()) ?? 24,
      paymentTerms: _termsController.text.trim(),
      additionalNotes: _notesController.text.trim(),
      status: widget.existingQuotation?.status ?? QuotationStatus.pending,
      createdAt: widget.existingQuotation?.createdAt ?? DateTime.now(),
    );

    if (_isEdit) {
      await widget.appState.updateQuotation(widget.requirement.id, quote);
    } else {
      widget.appState.submitQuotation(widget.requirement.id, quote);
    }

    if (mounted) {
      Navigator.pop(context);

      ProfessionalFeedback.showSuccess(
        context,
        title: _isEdit ? 'Quotation Updated' : 'Quotation Submitted',
        message: _isEdit
            ? 'Your revised commercial quotation has been sent to ${widget.requirement.hospitalName}.'
            : 'Your commercial quotation has been delivered to ${widget.requirement.hospitalName}.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final unitPrice = double.tryParse(_unitPriceController.text.trim()) ?? 0.0;
    final totalPrice = unitPrice * widget.requirement.quantity;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: const Color(0xFFCBD5E1), borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),

              // Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isEdit ? 'Edit Commercial Quotation' : 'Submit Commercial Quotation',
                        style: GoogleFonts.manrope(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.darkSlate),
                      ),
                      Text(
                        'Bid for RFQ #${widget.requirement.id.toUpperCase()}',
                        style: GoogleFonts.manrope(fontSize: 11.5, color: AppTheme.mutedSlate),
                      ),
                    ],
                  ),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, size: 20)),
                ],
              ),
              const Divider(height: 20),

              // Requirement Summary Box
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.requirement.productName,
                      style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.darkSlate),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Buyer: ${widget.requirement.hospitalName} • Needed: ${widget.requirement.quantity} ${widget.requirement.unit}',
                      style: GoogleFonts.manrope(fontSize: 11, color: AppTheme.mutedSlate),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Delivery Location: ${widget.requirement.deliveryLocation}',
                      style: GoogleFonts.manrope(fontSize: 11, color: AppTheme.mutedSlate),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Unit Price + Total Value (Perfectly Aligned Side-by-Side)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Unit Price (₹) *', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _unitPriceController,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                          style: GoogleFonts.manrope(fontSize: 13.5, fontWeight: FontWeight.w700),
                          decoration: InputDecoration(
                            prefixText: '₹ ',
                            hintText: '0',
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: AppTheme.deepTeal, width: 1.5)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total Value', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.darkSlate)),
                        const SizedBox(height: 6),
                        Container(
                          height: 48,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppTheme.midnightNavyWash,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppTheme.midnightNavyBorder),
                          ),
                          child: Text(
                            '₹${totalPrice.toStringAsFixed(0)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w900, color: AppTheme.midnightNavy),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Lead Time + Warranty Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Delivery Time (Days) *', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _deliveryDaysController,
                          keyboardType: TextInputType.number,
                          validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                          style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600),
                          decoration: InputDecoration(
                            suffixText: 'days',
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Warranty (Months) *', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _warrantyController,
                          keyboardType: TextInputType.number,
                          validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                          style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600),
                          decoration: InputDecoration(
                            suffixText: 'months',
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Payment Terms
              Text('Payment Terms *', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _termsController,
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                style: GoogleFonts.manrope(fontSize: 12.5),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 14),

              // Additional Notes & Inclusions
              Text('Additional Notes / Service Inclusions', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                style: GoogleFonts.manrope(fontSize: 12),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                  contentPadding: const EdgeInsets.all(10),
                ),
              ),
              const SizedBox(height: 22),

              // Send Quotation CTA
              Container(
                height: 48,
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
                    onTap: _isSubmitting ? null : _sendQuotation,
                    child: Center(
                      child: _isSubmitting
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : Text(
                              'Send Commercial Quotation',
                              style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white),
                            ),
                    ),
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

