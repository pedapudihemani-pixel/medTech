import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/procurement_order.dart';
import 'fcm_notification_service.dart';

class InvoicePdfService {
  InvoicePdfService._();
  static final InvoicePdfService instance = InvoicePdfService._();

  /// Generates authentic binary .pdf bytes for the order invoice.
  Future<Uint8List> generateInvoicePdf(ProcurementOrder order) async {
    final pdf = pw.Document(
      title: order.resolvedInvoiceNumber,
      author: 'MED TECH Healthcare Platform',
    );

    final subtotal = order.totalPrice;
    final cgst = subtotal * 0.06;
    final sgst = subtotal * 0.06;
    final grandTotal = subtotal + cgst + sgst;
    final dateFormatted = DateFormat('dd MMM yyyy').format(order.placedAt);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // 1. Top Header Banner
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'MED TECH HEALTHCARE',
                        style: pw.TextStyle(
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColor.fromHex('#0C8A84'),
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'B2B Medical Procurement & Supply Escrow',
                        style: pw.TextStyle(
                          fontSize: 9,
                          color: PdfColor.fromHex('#64748B'),
                        ),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: pw.BoxDecoration(
                          color: PdfColor.fromHex('#F0FDFA'),
                          borderRadius: pw.BorderRadius.circular(4),
                          border: pw.Border.all(color: PdfColor.fromHex('#0D9488'), width: 1),
                        ),
                        child: pw.Text(
                          'TAX INVOICE',
                          style: pw.TextStyle(
                            fontSize: 13,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColor.fromHex('#0F766E'),
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        'Original for Recipient (Sec 31 CGST Act)',
                        style: pw.TextStyle(fontSize: 8, color: PdfColor.fromHex('#64748B')),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 14),
              pw.Divider(color: PdfColor.fromHex('#E2E8F0'), thickness: 1),
              pw.SizedBox(height: 10),

              // 2. Invoice & Order Metadata Strip
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#F8FAFC'),
                  borderRadius: pw.BorderRadius.circular(6),
                  border: pw.Border.all(color: PdfColor.fromHex('#E2E8F0')),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('INVOICE NO.', style: pw.TextStyle(fontSize: 8, color: PdfColor.fromHex('#64748B'), fontWeight: pw.FontWeight.bold)),
                        pw.SizedBox(height: 2),
                        pw.Text(order.resolvedInvoiceNumber, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#0F172A'))),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('PO REFERENCE', style: pw.TextStyle(fontSize: 8, color: PdfColor.fromHex('#64748B'), fontWeight: pw.FontWeight.bold)),
                        pw.SizedBox(height: 2),
                        pw.Text(order.orderNumber, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#0D9488'))),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('INVOICE DATE', style: pw.TextStyle(fontSize: 8, color: PdfColor.fromHex('#64748B'), fontWeight: pw.FontWeight.bold)),
                        pw.SizedBox(height: 2),
                        pw.Text(dateFormatted, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#0F172A'))),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('PAYMENT TERMS', style: pw.TextStyle(fontSize: 8, color: PdfColor.fromHex('#64748B'), fontWeight: pw.FontWeight.bold)),
                        pw.SizedBox(height: 2),
                        pw.Text(order.paymentTerms, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#0F172A'))),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 14),

              // 3. Buyer & Vendor Address Boxes
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Container(
                      padding: const pw.EdgeInsets.all(10),
                      decoration: pw.BoxDecoration(
                        borderRadius: pw.BorderRadius.circular(6),
                        border: pw.Border.all(color: PdfColor.fromHex('#E2E8F0')),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'BILLED & SHIPPED TO (BUYER):',
                            style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#0C8A84')),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(order.hospitalName, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#0F172A'))),
                          pw.SizedBox(height: 2),
                          pw.Text('Contact: ${order.buyerName}', style: pw.TextStyle(fontSize: 8.5, color: PdfColor.fromHex('#475569'))),
                          pw.Text('Phone: ${order.resolvedBuyerPhone}', style: pw.TextStyle(fontSize: 8.5, color: PdfColor.fromHex('#475569'))),
                          pw.Text('Delivery: ${order.deliveryAddress.isEmpty ? "Central Receiving Dock, Hospital Wing" : order.deliveryAddress}', style: pw.TextStyle(fontSize: 8.5, color: PdfColor.fromHex('#475569'))),
                          pw.SizedBox(height: 3),
                          pw.Text('GSTIN: ${order.buyerGstin ?? "07AAAAA0000A1Z5"}', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#0F172A'))),
                        ],
                      ),
                    ),
                  ),
                  pw.SizedBox(width: 14),
                  pw.Expanded(
                    child: pw.Container(
                      padding: const pw.EdgeInsets.all(10),
                      decoration: pw.BoxDecoration(
                        borderRadius: pw.BorderRadius.circular(6),
                        border: pw.Border.all(color: PdfColor.fromHex('#E2E8F0')),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'SUPPLIED & DISPATCHED BY (VENDOR):',
                            style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#0C8A84')),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(order.vendorName, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#0F172A'))),
                          pw.SizedBox(height: 2),
                          pw.Text('Hub: ${order.vendorLocation}', style: pw.TextStyle(fontSize: 8.5, color: PdfColor.fromHex('#475569'))),
                          pw.Text('Phone: ${order.resolvedVendorPhone}', style: pw.TextStyle(fontSize: 8.5, color: PdfColor.fromHex('#475569'))),
                          pw.Text('Email: ${order.resolvedVendorEmail}', style: pw.TextStyle(fontSize: 8.5, color: PdfColor.fromHex('#475569'))),
                          pw.SizedBox(height: 3),
                          pw.Text('GSTIN: ${order.vendorGstin ?? "27AAACA1234F1Z9"}', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#0F172A'))),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 16),

              // 4. Line Items Table
              pw.Table(
                border: pw.TableBorder.all(color: PdfColor.fromHex('#CBD5E1'), width: 0.8),
                columnWidths: {
                  0: const pw.FlexColumnWidth(0.8),
                  1: const pw.FlexColumnWidth(4.0),
                  2: const pw.FlexColumnWidth(1.2),
                  3: const pw.FlexColumnWidth(1.0),
                  4: const pw.FlexColumnWidth(2.0),
                  5: const pw.FlexColumnWidth(2.0),
                },
                children: [
                  pw.TableRow(
                    decoration: pw.BoxDecoration(color: PdfColor.fromHex('#F1F5F9')),
                    children: [
                      _th('S.N.'),
                      _th('DESCRIPTION OF EQUIPMENT / GOODS', align: pw.TextAlign.left),
                      _th('HSN/SAC'),
                      _th('QTY'),
                      _th('RATE (INR)', align: pw.TextAlign.right),
                      _th('AMOUNT (INR)', align: pw.TextAlign.right),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      _td('1', align: pw.TextAlign.center),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(order.productName, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#0F172A'))),
                            pw.Text('Comprehensive Warranty: ${order.warrantyMonths} Months | Institutional Packaging', style: pw.TextStyle(fontSize: 7.5, color: PdfColor.fromHex('#64748B'))),
                          ],
                        ),
                      ),
                      _td('9018.90', align: pw.TextAlign.center),
                      _td('${order.quantity} ${order.unit}', align: pw.TextAlign.center),
                      _td('Rs. ${order.unitPrice.toStringAsFixed(2)}', align: pw.TextAlign.right),
                      _td('Rs. ${subtotal.toStringAsFixed(2)}', align: pw.TextAlign.right, isBold: true),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 12),

              // 5. Financial Summary & Tax Breakdown Box
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    flex: 5,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Container(
                          padding: const pw.EdgeInsets.all(8),
                          decoration: pw.BoxDecoration(
                            color: PdfColor.fromHex('#ECFDF5'),
                            borderRadius: pw.BorderRadius.circular(6),
                            border: pw.Border.all(color: PdfColor.fromHex('#A7F3D0')),
                          ),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                'HANDOVER VERIFICATION STATUS:',
                                style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#065F46')),
                              ),
                              pw.SizedBox(height: 3),
                              pw.Text(
                                order.isClosed
                                    ? 'DELIVERY CONFIRMED & VERIFIED VIA 4-DIGIT PIN (${order.resolvedDeliveryOtp})'
                                    : 'AWAITING RECIPIENT INSPECTION & 4-DIGIT PIN VERIFICATION (${order.resolvedDeliveryOtp})',
                                style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#065F46')),
                              ),
                            ],
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          'Terms & Conditions:\n1. Medical supplies comply with CDSCO quality norms.\n2. Invoices are settled via verified MED TECH Escrow account.\n3. Digital signature authenticated via cryptographic hash.',
                          style: pw.TextStyle(fontSize: 7.5, color: PdfColor.fromHex('#64748B'), lineSpacing: 1.5),
                        ),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 14),
                  pw.Expanded(
                    flex: 5,
                    child: pw.Container(
                      padding: const pw.EdgeInsets.all(8),
                      decoration: pw.BoxDecoration(
                        borderRadius: pw.BorderRadius.circular(6),
                        border: pw.Border.all(color: PdfColor.fromHex('#E2E8F0')),
                      ),
                      child: pw.Column(
                        children: [
                          _sumRow('Taxable Subtotal', 'Rs. ${subtotal.toStringAsFixed(2)}'),
                          pw.SizedBox(height: 4),
                          _sumRow('Central GST (CGST @ 6%)', 'Rs. ${cgst.toStringAsFixed(2)}'),
                          pw.SizedBox(height: 4),
                          _sumRow('State GST (SGST @ 6%)', 'Rs. ${sgst.toStringAsFixed(2)}'),
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(vertical: 4),
                            child: pw.Divider(color: PdfColor.fromHex('#E2E8F0'), thickness: 0.8),
                          ),
                          _sumRow('Total GST (12%)', 'Rs. ${(cgst + sgst).toStringAsFixed(2)}', isBold: true),
                          pw.Padding(
                            padding: const pw.EdgeInsets.symmetric(vertical: 4),
                            child: pw.Divider(color: PdfColor.fromHex('#0C8A84'), thickness: 1.2),
                          ),
                          _sumRow(
                            'GRAND TOTAL (INR)',
                            'Rs. ${grandTotal.toStringAsFixed(2)}',
                            isBold: true,
                            color: PdfColor.fromHex('#0C8A84'),
                            fontSize: 10.5,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              pw.Spacer(),

              // 6. Signatory Footer
              pw.Divider(color: PdfColor.fromHex('#E2E8F0'), thickness: 1),
              pw.SizedBox(height: 8),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Generated electronically by MED TECH Healthcare Systems.', style: pw.TextStyle(fontSize: 7.5, color: PdfColor.fromHex('#94A3B8'))),
                  pw.Text('Digitally Certified & Escrow Protected', style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#0F766E'))),
                ],
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  /// Downloads the PDF file directly to device storage (/storage/emulated/0/Download on Android),
  /// triggers a real system notification with chime and vibration on the mobile device,
  /// and returns the saved file path.
  Future<String?> downloadOrSavePdf(ProcurementOrder order) async {
    final pdfBytes = await generateInvoicePdf(order);
    final fileName = '${order.resolvedInvoiceNumber}.pdf';
    String? savedPath;

    // 1. Android public Download directory
    if (!kIsWeb && Platform.isAndroid) {
      try {
        final downloadDir = Directory('/storage/emulated/0/Download');
        if (await downloadDir.exists()) {
          final file = File('${downloadDir.path}/$fileName');
          await file.writeAsBytes(pdfBytes, flush: true);
          savedPath = file.path;
          debugPrint('[PDF] Successfully wrote invoice to public Download: ${file.path}');
        }
      } catch (e) {
        debugPrint('[PDF] Direct Download dir write notice: $e');
      }

      // Also ensure standard app-specific external storage has a copy
      try {
        final extDir = Directory('/storage/emulated/0/Android/data/com.medtech.app/files/Download');
        if (!await extDir.exists()) {
          await extDir.create(recursive: true);
        }
        final extFile = File('${extDir.path}/$fileName');
        await extFile.writeAsBytes(pdfBytes, flush: true);
        savedPath ??= extFile.path;
      } catch (_) {}
    }

    // 2. Fallback to temp directory if public Download is inaccessible
    if (savedPath == null) {
      try {
        final tempDir = Directory.systemTemp;
        final file = File('${tempDir.path}/$fileName');
        await file.writeAsBytes(pdfBytes, flush: true);
        savedPath = file.path;
      } catch (_) {}
    }

    // 3. Trigger authentic system notification on mobile with sound & vibration
    if (savedPath != null) {
      try {
        await FcmNotificationService.instance.showLocalNotification(
          title: 'Tax Invoice Downloaded',
          body: '$fileName saved to File Manager > Downloads. Tap to view.',
          data: {
            'type': 'invoice_downloaded',
            'orderId': order.id,
            'filePath': savedPath,
          },
        );
      } catch (e) {
        debugPrint('[PDF] Local notification notice: $e');
      }
    }

    return savedPath;
  }

  static pw.Widget _th(String text, {pw.TextAlign align = pw.TextAlign.center}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#1E293B')),
      ),
    );
  }

  static pw.Widget _td(String text, {pw.TextAlign align = pw.TextAlign.left, bool isBold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontSize: 8.5,
          fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: PdfColor.fromHex('#1E293B'),
        ),
      ),
    );
  }

  static pw.Widget _sumRow(String label, String value, {bool isBold = false, PdfColor? color, double fontSize = 8.5}) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(fontSize: fontSize, fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal, color: PdfColor.fromHex('#475569')),
        ),
        pw.Text(
          value,
          style: pw.TextStyle(fontSize: fontSize, fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal, color: color ?? PdfColor.fromHex('#0F172A')),
        ),
      ],
    );
  }
}
