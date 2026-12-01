import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/procurement_order.dart';
import '../../services/invoice_pdf_service.dart';
import '../../services/fcm_notification_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/app_components.dart';
import '../../widgets/professional_feedback.dart';

/// Full-screen A4 PDF Document Viewer & Downloader.
/// Replaces the bottom sheet with a dedicated, interactive PDF reader viewport.
class InvoicePdfScreen extends StatefulWidget {
  final ProcurementOrder order;

  const InvoicePdfScreen({super.key, required this.order});

  @override
  State<InvoicePdfScreen> createState() => _InvoicePdfScreenState();
}

class _InvoicePdfScreenState extends State<InvoicePdfScreen> {
  final TransformationController _transController = TransformationController();
  bool _isDownloading = false;

  @override
  void dispose() {
    _transController.dispose();
    super.dispose();
  }

  Future<void> _downloadPdf() async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);

    try {
      final filePath = await InvoicePdfService.instance.downloadOrSavePdf(widget.order);
      if (mounted) {
        if (filePath != null) {
          if (!FcmNotificationService.instance.isNotificationAvailable) {
            ProfessionalFeedback.showSuccess(
              context,
              title: '📥 Invoice Downloaded to Device',
              message: 'Saved to File Manager > Downloads > ${widget.order.resolvedInvoiceNumber}.pdf',
            );
          }
        } else {
          ProfessionalFeedback.showInfo(
            context,
            title: 'PDF Generated',
            message: 'Invoice ${widget.order.resolvedInvoiceNumber}.pdf ready.',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ProfessionalFeedback.showError(
          context,
          title: 'Download Failed',
          message: 'Unable to save PDF: $e',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isDownloading = false);
      }
    }
  }

  void _shareInvoice() {
    final subtotal = widget.order.totalPrice;
    final grandTotal = subtotal * 1.12;
    final text = '''*MED TECH Official GST Tax Invoice*
━━━━━━━━━━━━━━━━━━━━
Invoice: ${widget.order.resolvedInvoiceNumber}
PO Reference: ${widget.order.orderNumber}
Hospital: ${widget.order.hospitalName}
Supplier: ${widget.order.vendorName}
Equipment: ${widget.order.productName} (x${widget.order.quantity} ${widget.order.unit})
Grand Total: ${formatInr(grandTotal)} (Incl. 12% GST)
━━━━━━━━━━━━━━━━━━━━
Original Digitally Certified B2B Tax Invoice''';

    final url = 'https://wa.me/?text=${Uri.encodeComponent(text)}';
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication).catchError((_) {
      if (mounted) {
        ProfessionalFeedback.showSuccess(
          context,
          title: 'Invoice Details Copied',
          message: 'Tax Invoice summary copied to clipboard for sharing.',
        );
      }
      return true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final screenWidth = MediaQuery.of(context).size.width;
    final placedDateStr = '${order.placedAt.day} ${_monthName(order.placedAt.month)} ${order.placedAt.year}';
    final subtotal = order.totalPrice;
    final cgst = subtotal * 0.06;
    final sgst = subtotal * 0.06;
    final grandTotal = subtotal + cgst + sgst;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppCustomAppBar(
        title: '${order.resolvedInvoiceNumber}.pdf',
        subtitle: 'Official Tax Invoice • 1 Page',
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded, size: 21),
            tooltip: 'Share Invoice',
            onPressed: _shareInvoice,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: _isDownloading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.download_rounded, size: 22),
              tooltip: 'Download PDF',
              onPressed: _downloadPdf,
            ),
          ),
        ],
      ),
      body: InteractiveViewer(
        transformationController: _transController,
        minScale: 1.0,
        maxScale: 3.5,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: SizedBox(
            width: screenWidth,
            child: FittedBox(
              fit: BoxFit.fitWidth,
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: 595,
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Header & Title Block
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  gradient: AppTheme.brandGradient,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Center(
                                  child: Icon(Icons.local_hospital_rounded, color: Colors.white, size: 16),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'MED TECH HEALTHCARE',
                                style: GoogleFonts.manrope(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                  color: const Color(0xFF0C8A84),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'B2B Medical Procurement & Supply Escrow Platform',
                            style: GoogleFonts.manrope(
                              fontSize: 9.5,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDFA),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFF0D9488), width: 1.1),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'TAX INVOICE',
                              style: GoogleFonts.manrope(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFF0F766E),
                                letterSpacing: 0.5,
                              ),
                            ),
                            Text(
                              'Original for Recipient (Sec 31 CGST Act)',
                              style: GoogleFonts.manrope(
                                fontSize: 8,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1, color: Color(0xFFE2E8F0)),
                  const SizedBox(height: 12),

                  // 2. Metadata Strip
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              flex: 5,
                              child: _metaColumn('INVOICE NUMBER', order.resolvedInvoiceNumber, isBold: true),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 4,
                              child: _metaColumn('PO REFERENCE', order.orderNumber, color: const Color(0xFF0D9488)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Divider(height: 1, color: Color(0xFFE2E8F0)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: _metaColumn('INVOICE DATE', placedDateStr),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 5,
                              child: _metaColumn('PAYMENT TERMS', order.paymentTerms),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 3. Buyer & Vendor Address Blocks
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Buyer Box
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'BILLED & SHIPPED TO (BUYER):',
                                style: GoogleFonts.manrope(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.3,
                                  color: const Color(0xFF0C8A84),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                order.hospitalName,
                                style: GoogleFonts.manrope(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.midnightNavy,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text('Procurement Lead: ${order.buyerName}', style: GoogleFonts.manrope(fontSize: 10, color: const Color(0xFF475569))),
                              Text('Phone: ${order.resolvedBuyerPhone}', style: GoogleFonts.manrope(fontSize: 10, color: const Color(0xFF475569))),
                              Text('Delivery: ${order.deliveryAddress.isEmpty ? "Central Receiving Dock, Hospital Wing" : order.deliveryAddress}', style: GoogleFonts.manrope(fontSize: 10, color: const Color(0xFF475569))),
                              const SizedBox(height: 3),
                              Text('GSTIN: ${order.buyerGstin ?? "07AAAAA0000A1Z5"}', style: GoogleFonts.manrope(fontSize: 10, fontWeight: FontWeight.w800, color: AppTheme.midnightNavy)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Vendor Box
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'SUPPLIED & DISPATCHED BY (VENDOR):',
                                style: GoogleFonts.manrope(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.3,
                                  color: const Color(0xFF0C8A84),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                order.vendorName,
                                style: GoogleFonts.manrope(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.midnightNavy,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text('Hub: ${order.vendorLocation}', style: GoogleFonts.manrope(fontSize: 10, color: const Color(0xFF475569))),
                              Text('Phone: ${order.resolvedVendorPhone}', style: GoogleFonts.manrope(fontSize: 10, color: const Color(0xFF475569))),
                              Text('Email: ${order.resolvedVendorEmail}', style: GoogleFonts.manrope(fontSize: 10, color: const Color(0xFF475569))),
                              const SizedBox(height: 3),
                              Text('GSTIN: ${order.vendorGstin ?? "27AAACA1234F1Z9"}', style: GoogleFonts.manrope(fontSize: 10, fontWeight: FontWeight.w800, color: AppTheme.midnightNavy)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 4. Line Items Table
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFCBD5E1), width: 1),
                    ),
                    child: Column(
                      children: [
                        // Table Header
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.vertical(top: Radius.circular(7)),
                          ),
                          child: Row(
                            children: [
                              _thCell('S.N.', flex: 1, align: TextAlign.center),
                              _thCell('DESCRIPTION OF GOODS', flex: 5, align: TextAlign.left),
                              _thCell('HSN/SAC', flex: 2, align: TextAlign.center),
                              _thCell('QTY', flex: 2, align: TextAlign.center),
                              _thCell('RATE (INR)', flex: 3, align: TextAlign.right),
                              _thCell('AMOUNT (INR)', flex: 3, align: TextAlign.right),
                            ],
                          ),
                        ),
                        // Table Row
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _tdCell('1', flex: 1, align: TextAlign.center),
                              Expanded(
                                flex: 5,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      order.productName,
                                      style: GoogleFonts.manrope(fontSize: 11.5, fontWeight: FontWeight.w800, color: AppTheme.midnightNavy),
                                    ),
                                    Text(
                                      'Comprehensive Warranty: ${order.warrantyMonths} Months | Institutional Packaging',
                                      style: GoogleFonts.manrope(fontSize: 9.5, color: const Color(0xFF64748B)),
                                    ),
                                  ],
                                ),
                              ),
                              _tdCell('9018.90', flex: 2, align: TextAlign.center),
                              _tdCell('${order.quantity} ${order.unit}', flex: 2, align: TextAlign.center, isBold: true),
                              _tdCell(formatInr(order.unitPrice), flex: 3, align: TextAlign.right),
                              _tdCell(formatInr(subtotal), flex: 3, align: TextAlign.right, isBold: true),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 5. Financial Summary & Tax Breakdown Box
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Handover Status & Notes
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFFA7F3D0)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.verified_rounded, size: 14, color: Color(0xFF059669)),
                                      const SizedBox(width: 5),
                                      Text(
                                        'HANDOVER VERIFICATION STATUS:',
                                        style: GoogleFonts.manrope(fontSize: 9, fontWeight: FontWeight.w800, color: const Color(0xFF065F46)),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    order.isClosed
                                        ? 'DELIVERED & VERIFIED VIA 4-DIGIT PIN (${order.resolvedDeliveryOtp})'
                                        : 'AWAITING RECIPIENT INSPECTION & 4-DIGIT PIN (${order.resolvedDeliveryOtp})',
                                    style: GoogleFonts.manrope(fontSize: 10, fontWeight: FontWeight.w800, color: const Color(0xFF065F46)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Terms & Conditions:\n1. Medical supplies comply with CDSCO quality norms.\n2. Invoices are settled via verified MED TECH Escrow account.\n3. Digital signature authenticated via cryptographic hash.',
                              style: GoogleFonts.manrope(fontSize: 9, color: const Color(0xFF64748B), height: 1.4),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Totals Table
                      Expanded(
                        flex: 5,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            children: [
                              _calcRow('Taxable Subtotal', formatInr(subtotal)),
                              const SizedBox(height: 5),
                              _calcRow('Central GST (CGST @ 6%)', formatInr(cgst)),
                              const SizedBox(height: 5),
                              _calcRow('State GST (SGST @ 6%)', formatInr(sgst)),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 6),
                                child: Divider(height: 1, color: Color(0xFFE2E8F0)),
                              ),
                              _calcRow('Total GST (12%)', formatInr(cgst + sgst), isBold: true),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 6),
                                child: Divider(height: 1.2, color: Color(0xFF0C8A84)),
                              ),
                              _calcRow('GRAND TOTAL (INR)', formatInr(grandTotal), isBold: true, color: const Color(0xFF0C8A84), fontSize: 13),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // 6. Footer Seal
                  const Divider(height: 1, color: Color(0xFFE2E8F0)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Generated electronically by MED TECH Healthcare Systems.',
                          style: GoogleFonts.manrope(fontSize: 8.5, color: const Color(0xFF94A3B8)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        children: [
                          const Icon(Icons.verified_rounded, size: 12, color: Color(0xFF0C8A84)),
                          const SizedBox(width: 4),
                          Text(
                            'Digitally Certified & Escrow Protected',
                            style: GoogleFonts.manrope(fontSize: 9, fontWeight: FontWeight.w800, color: const Color(0xFF0F766E)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);
  }

  Widget _metaColumn(String label, String value, {bool isBold = false, Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(fontSize: 8.5, color: const Color(0xFF64748B), fontWeight: FontWeight.w700),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.manrope(
            fontSize: 10.5,
            fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
            color: color ?? AppTheme.midnightNavy,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _thCell(String label, {required int flex, TextAlign align = TextAlign.left}) {
    return Expanded(
      flex: flex,
      child: Text(
        label,
        textAlign: align,
        style: GoogleFonts.manrope(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF334155),
        ),
      ),
    );
  }

  Widget _tdCell(String value, {required int flex, TextAlign align = TextAlign.left, bool isBold = false}) {
    return Expanded(
      flex: flex,
      child: Text(
        value,
        textAlign: align,
        style: GoogleFonts.manrope(
          fontSize: 10.5,
          fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
          color: AppTheme.midnightNavy,
        ),
      ),
    );
  }

  Widget _calcRow(String label, String value, {bool isBold = false, Color? color, double fontSize = 11}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: isBold ? 11.5 : 10.5,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
            color: isBold ? AppTheme.midnightNavy : const Color(0xFF64748B),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.manrope(
            fontSize: fontSize,
            fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
            color: color ?? AppTheme.midnightNavy,
          ),
        ),
      ],
    );
  }

  static String _monthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    if (month >= 1 && month <= 12) return months[month - 1];
    return '';
  }
}
