import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/procurement_order.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/app_components.dart';
import '../../widgets/order_widgets.dart';
import '../../widgets/professional_feedback.dart';

import '../../services/med_tech_api_service.dart';
import '../../services/invoice_pdf_service.dart';
import '../../services/fcm_notification_service.dart';
import '../chat/chat_screen.dart';
import 'invoice_pdf_screen.dart';

/// Order tracking with a stage timeline and the next action for the signed-in
/// role (vendor: accept → process → dispatch → deliver, buyer: confirm receipt).
class OrderDetailScreen extends StatefulWidget {
  final AppState appState;
  final String orderId;
  final ProcurementOrder? initialOrder;

  const OrderDetailScreen({
    super.key,
    required this.appState,
    required this.orderId,
    this.initialOrder,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  bool _isLoading = false;

  AppState get appState => widget.appState;

  @override
  void initState() {
    super.initState();
    if (widget.initialOrder != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.appState.upsertOrder(widget.initialOrder!);
        }
      });
    }
    final existing = widget.appState.orderById(widget.orderId) ?? widget.initialOrder;
    if (existing == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _fetchOrder();
        }
      });
    }
  }

  Future<void> _fetchOrder() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final order = await MedTechApiService.instance.fetchOrderById(widget.orderId);
      if (order != null) {
        widget.appState.upsertOrder(order);
      } else {
        await widget.appState.syncWithBackend();
      }
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final order = appState.orderById(widget.orderId) ?? widget.initialOrder;

        // 1. Loading state while fetching order details
        if (_isLoading && order == null) {
          return Scaffold(
            backgroundColor: AppTheme.lightBg,
            appBar: const AppCustomAppBar(title: 'Order Details'),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 38,
                    height: 38,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(AppTheme.deepTeal),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Loading Order Details...',
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.midnightNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Retrieving procurement order & tracking data',
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      color: AppTheme.mutedSlate,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // 2. Beautiful institutional error state instead of raw "Order not found" text
        if (order == null) {
          return Scaffold(
            backgroundColor: AppTheme.lightBg,
            appBar: const AppCustomAppBar(title: 'Order Details'),
            body: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.deepTeal.withValues(alpha: 0.08),
                        border: Border.all(
                          color: AppTheme.deepTeal.withValues(alpha: 0.22),
                          width: 1.5,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.receipt_long_outlined,
                          size: 40,
                          color: AppTheme.deepTeal,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Order Details Unavailable',
                      style: GoogleFonts.manrope(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.midnightNavy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Text(
                        'Unable to find record for PO reference "${widget.orderId}". The order may still be generating or may belong to another account.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.manrope(
                          fontSize: 12.5,
                          color: AppTheme.mutedSlate,
                          height: 1.45,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _fetchOrder,
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          label: Text(
                            'Retry',
                            style: GoogleFonts.manrope(fontSize: 12.5, fontWeight: FontWeight.w700),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.deepTeal,
                            side: const BorderSide(color: AppTheme.deepTeal, width: 1.2),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back_rounded, size: 16),
                          label: Text(
                            'Go Back',
                            style: GoogleFonts.manrope(fontSize: 12.5, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.midnightNavy,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 0,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final action = _nextAction(context, order);

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (bool didPop, dynamic result) async {
            if (didPop) return;
            Navigator.of(context).pop();
          },
          child: Scaffold(
            backgroundColor: AppTheme.lightBg,
            appBar: AppCustomAppBar(
            title: order.orderNumber,
            subtitle: 'Institutional Procurement PO',
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(child: OrderStatusBadge(stage: order.stage)),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              // 1. Top Card: Theme gradient status hero card (as requested: "previous ga theme color tho card undedhi ga nakku ala kavali top lo")
              _statusHero(order),
              const SizedBox(height: 12),

              // 2. Delivery Handover PIN Card (for Buyer when order is shipped, delivered, or completed)
              if (!appState.isVendor &&
                  (order.stage == OrderStage.shipped ||
                      order.stage == OrderStage.delivered ||
                      order.stage == OrderStage.completed)) ...[
                _deliveryPinCard(order),
                const SizedBox(height: 12),
              ],

              // 3. Order Tracking Timeline
              _card(
                title: 'Order Tracking',
                child: _Timeline(order: order),
              ),
              const SizedBox(height: 12),

              // 4. Order Summary
              _card(title: 'Order Summary', child: _summary(order)),

              // 5. Shipment Card (if tracking available)
              if (order.trackingNumber != null) ...[
                const SizedBox(height: 12),
                _card(title: 'Shipment', child: _shipment(order)),
              ],
              const SizedBox(height: 12),

              // 6. Tax Invoice & Official Commercial Receipt Card
              _invoiceAndReceiptCard(order),
              const SizedBox(height: 12),

              // 7. Direct Counterparty Communication & Contact Card (Buyer <-> Vendor)
              _counterpartyContactCard(order),
            ],
          ),
          bottomNavigationBar: action == null
              ? null
              : SafeArea(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: const Border(top: BorderSide(color: AppTheme.borderGrey)),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, -4))],
                    ),
                    child: action,
                  ),
                ),
          ),
        );
      },
    );
  }

  // ───────────────────────── Role-specific actions ─────────────────────────

  Widget? _nextAction(BuildContext context, ProcurementOrder order) {
    String? label;
    IconData icon = Icons.check_rounded;
    VoidCallback? onTap;

    if (appState.isVendor) {
      switch (order.stage) {
        case OrderStage.placed:
          label = 'Accept Order';
          icon = Icons.thumb_up_alt_rounded;
          onTap = () {
            appState.acceptOrder(order.id);
            _showFeedbackIfNoNotification(context, title: 'Order Accepted', message: '${order.orderNumber} is confirmed. Start processing when ready.');
          };
        case OrderStage.accepted:
          label = 'Start Processing';
          icon = Icons.precision_manufacturing_rounded;
          onTap = () {
            appState.startProcessing(order.id);
            _showFeedbackIfNoNotification(context, title: 'Processing Started', message: 'The hospital can now track preparation of ${order.productName}.');
          };
        case OrderStage.processing:
          label = 'Dispatch Order';
          icon = Icons.local_shipping_rounded;
          onTap = () => _openDispatchSheet(context, order);
        case OrderStage.shipped:
        case OrderStage.delivered:
          label = 'Verify Handover OTP & Complete';
          icon = Icons.verified_user_rounded;
          onTap = () => _openOtpVerificationSheet(context, order);
        default:
          return null;
      }
    } else {
      // For Buyer: Handover is authenticated strictly via the 4-digit Delivery Handover PIN.
      // Order ONLY completes once the vendor verifies the OTP entered from the buyer.
      return null;
    }

    return SizedBox(
      height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppTheme.brandGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: AppTheme.careTeal.withValues(alpha: 0.32), blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text(label, style: GoogleFonts.manrope(fontSize: 15.5, fontWeight: FontWeight.w800, color: Colors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showFeedbackIfNoNotification(BuildContext context, {required String title, required String message}) {
    if (!FcmNotificationService.instance.isNotificationAvailable) {
      ProfessionalFeedback.showSuccess(context, title: title, message: message);
    }
  }

  void _openDispatchSheet(BuildContext context, ProcurementOrder order) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DispatchSheet(
        order: order,
        onDispatch: (carrier, tracking) {
          appState.dispatchOrder(order.id, carrier: carrier, trackingNumber: tracking);
          _showFeedbackIfNoNotification(context, title: 'Order Dispatched', message: 'Shipment is on its way via $carrier.');
        },
      ),
    );
  }

  void _openOtpVerificationSheet(BuildContext context, ProcurementOrder order) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _OtpVerificationSheet(
        order: order,
        appState: appState,
      ),
    );
  }

  Widget _deliveryPinCard(ProcurementOrder order) {
    final otp = order.resolvedDeliveryOtp;
    final isCompleted = order.stage == OrderStage.completed;

    if (isCompleted) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFECFDF5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFA7F3D0)),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Color(0xFF059669), size: 17),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Handover Verified & Completed (PIN: $otp)',
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF065F46),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF0D9488).withValues(alpha: 0.30),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0D9488).withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row with Expanded to prevent right overflow
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5.5),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDFA),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const Icon(
                  Icons.shield_outlined,
                  color: Color(0xFF0D9488),
                  size: 15,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DELIVERY HANDOVER PIN',
                      style: GoogleFonts.manrope(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                        color: AppTheme.midnightNavy,
                      ),
                    ),
                    Text(
                      'Share with delivery agent after inspection',
                      style: GoogleFonts.manrope(
                        fontSize: 10.5,
                        color: AppTheme.mutedSlate,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              // Clean Icon-only Copy Button (text removed as requested)
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: otp));
                    ProfessionalFeedback.showSuccess(
                      context,
                      title: 'PIN Copied',
                      message: 'Delivery PIN $otp copied to clipboard.',
                    );
                  },
                  borderRadius: BorderRadius.circular(7),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDFA),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: const Color(0xFF99F6E4),
                        width: 1.1,
                      ),
                    ),
                    child: const Icon(
                      Icons.copy_rounded,
                      size: 14,
                      color: Color(0xFF0D9488),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 4 Compact, beautifully proportioned digit boxes
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < otp.length && i < 4; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Container(
                  width: 44,
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDFA),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFF0D9488),
                      width: 1.3,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      otp[i],
                      style: GoogleFonts.manrope(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF0F766E),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 9),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.info_outline_rounded, size: 12, color: AppTheme.mutedSlate),
              const SizedBox(width: 4.5),
              Flexible(
                child: Text(
                  'Share PIN only after physical receipt verification',
                  style: GoogleFonts.manrope(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.mutedSlate,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────────────────────── Counterparty Contact Card ─────────────────────────

  Widget _counterpartyContactCard(ProcurementOrder order) {
    final isVendor = appState.isVendor;
    final displayName = isVendor ? order.hospitalName : order.vendorName;
    final roleSubtitle = isVendor
        ? '${order.buyerName.isNotEmpty ? order.buyerName : "Procurement Authority"} • Hospital Buyer'
        : '${order.vendorLocation.isNotEmpty ? order.vendorLocation : "Certified Medical Supplier"} • Fulfillment Partner';
    final targetPhone = isVendor ? order.resolvedBuyerPhone : order.resolvedVendorPhone;
    final targetEmail = isVendor ? order.resolvedBuyerEmail : order.resolvedVendorEmail;
    final targetAvatarUrl = isVendor ? order.buyerAvatarUrl : order.vendorAvatarUrl;
    final targetRecipientId = isVendor
        ? (order.buyerId != null && order.buyerId!.isNotEmpty ? order.buyerId! : 'buyer_793e77e5')
        : (order.vendorId != null && order.vendorId!.isNotEmpty ? order.vendorId! : 'vendor_69352789');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Badge
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5.5),
                decoration: BoxDecoration(
                  color: AppTheme.deepTeal.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(
                  isVendor ? Icons.local_hospital_rounded : Icons.store_rounded,
                  color: AppTheme.deepTeal,
                  size: 15,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isVendor ? 'Hospital Buyer & Receiving Desk' : 'Medical Supplier & Fulfilment Desk',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.midnightNavy,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.verified_rounded, size: 10, color: Color(0xFF059669)),
                    const SizedBox(width: 3),
                    Text(
                      'VERIFIED',
                      style: GoogleFonts.manrope(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF065F46),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Profile row with photo / avatar + details
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: isVendor
                            ? [const Color(0xFF0C8A84), const Color(0xFF065F46)]
                            : [const Color(0xFF0F172A), const Color(0xFF1E293B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: (targetAvatarUrl != null && targetAvatarUrl.startsWith('http'))
                        ? ClipOval(
                            child: Image.network(
                              targetAvatarUrl,
                              width: 46,
                              height: 46,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => _profileInitials(displayName),
                            ),
                          )
                        : _profileInitials(displayName),
                  ),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      padding: const EdgeInsets.all(2.5),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFF059669),
                        size: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.midnightNavy,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      roleSubtitle,
                      style: GoogleFonts.manrope(
                        fontSize: 11,
                        color: AppTheme.mutedSlate,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.phone_rounded, size: 11, color: AppTheme.deepTeal),
                        const SizedBox(width: 4),
                        Text(
                          targetPhone,
                          style: GoogleFonts.manrope(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.deepTeal,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text('•', style: TextStyle(color: Colors.grey.shade400, fontSize: 11)),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            targetEmail,
                            style: GoogleFonts.manrope(
                              fontSize: 11,
                              color: AppTheme.mutedSlate,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Primary Actions: Call, WhatsApp, In-App Chat
          Row(
            children: [
              // 1. Call Button
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _callContact(targetPhone),
                    borderRadius: BorderRadius.circular(9),
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDFA),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: const Color(0xFF99F6E4), width: 1.1),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.phone_in_talk_rounded, size: 14, color: AppTheme.deepTeal),
                          const SizedBox(width: 5),
                          Text(
                            'Call',
                            style: GoogleFonts.manrope(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.deepTeal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // 2. WhatsApp Button
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _openWhatsApp(targetPhone, displayName, order),
                    borderRadius: BorderRadius.circular(9),
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        color: const Color(0xFF128C7E),
                        borderRadius: BorderRadius.circular(9),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF128C7E).withValues(alpha: 0.25),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.chat_bubble_rounded, size: 14, color: Colors.white),
                          const SizedBox(width: 5),
                          Text(
                            'WhatsApp',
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
              ),
              const SizedBox(width: 8),

              // 3. In-App Chat Button
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _openInAppChat(targetRecipientId, displayName, order),
                    borderRadius: BorderRadius.circular(9),
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppTheme.midnightNavy,
                        borderRadius: BorderRadius.circular(9),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.midnightNavy.withValues(alpha: 0.20),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.forum_rounded, size: 14, color: Colors.white),
                          const SizedBox(width: 5),
                          Text(
                            'Chat',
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
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Secondary Actions: Email PO & Share Details
          Row(
            children: [
              // 4. Email Button
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _emailContact(targetEmail, displayName, order),
                    borderRadius: BorderRadius.circular(9),
                    child: Container(
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.1),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.email_outlined, size: 14, color: AppTheme.midnightNavy),
                          const SizedBox(width: 6),
                          Text(
                            'Email PO',
                            style: GoogleFonts.manrope(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.midnightNavy,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // 5. Share Button
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _shareOrderDetails(targetPhone, displayName, order),
                    borderRadius: BorderRadius.circular(9),
                    child: Container(
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.1),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.share_rounded, size: 13, color: AppTheme.midnightNavy),
                          const SizedBox(width: 6),
                          Text(
                            'Share Details',
                            style: GoogleFonts.manrope(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.midnightNavy,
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
    );
  }

  // ───────────────────────── Tax Invoice & Commercial Receipt Card ─────────────────────────

  Widget _invoiceAndReceiptCard(ProcurementOrder order) {
    final subtotal = order.totalPrice;
    final gst = subtotal * 0.12;
    final grandTotal = subtotal + gst;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDFA),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.receipt_long_rounded, color: Color(0xFF0D9488), size: 18),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Official Tax Invoice & Receipt',
                      style: GoogleFonts.manrope(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.midnightNavy,
                      ),
                    ),
                    Text(
                      'GST Compliant Commercial B2B Receipt',
                      style: GoogleFonts.manrope(
                        fontSize: 10.5,
                        color: AppTheme.mutedSlate,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDFA),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF99F6E4)),
                ),
                child: Text(
                  order.resolvedInvoiceNumber,
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F766E),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                _invoiceRow('Taxable Subtotal', formatInr(subtotal)),
                const SizedBox(height: 5),
                _invoiceRow('Applicable GST (12%)', formatInr(gst)),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Divider(height: 1, color: Color(0xFFE2E8F0)),
                ),
                _invoiceRow('Grand Total (Incl. GST)', formatInr(grandTotal), isBold: true, textColor: const Color(0xFF0F766E)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _openInvoicePdfScreen(context, order),
                    borderRadius: BorderRadius.circular(9),
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDFA),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: const Color(0xFF0D9488), width: 1.1),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.picture_as_pdf_rounded, size: 14, color: Color(0xFF0D9488)),
                          const SizedBox(width: 5),
                          Text(
                            'View Invoice (PDF)',
                            style: GoogleFonts.manrope(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0D9488),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _downloadInvoicePdf(context, order),
                    borderRadius: BorderRadius.circular(9),
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: AppTheme.brandGradient,
                        borderRadius: BorderRadius.circular(9),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.careTeal.withValues(alpha: 0.28),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.download_rounded, size: 14, color: Colors.white),
                          const SizedBox(width: 5),
                          Text(
                            'Download PDF',
                            style: GoogleFonts.manrope(
                              fontSize: 12,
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
    );
  }

  Widget _invoiceRow(String label, String value, {bool isBold = false, Color? textColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: isBold ? 12.5 : 11.5,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
            color: isBold ? AppTheme.midnightNavy : AppTheme.mutedSlate,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.manrope(
            fontSize: isBold ? 13 : 11.5,
            fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
            color: textColor ?? AppTheme.midnightNavy,
          ),
        ),
      ],
    );
  }

  Widget _profileInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    String initials = 'MT';
    if (parts.isNotEmpty && parts.first.isNotEmpty) {
      initials = parts.first[0];
      if (parts.length > 1 && parts.last.isNotEmpty) {
        initials += parts.last[0];
      }
    }
    return Center(
      child: Text(
        initials.toUpperCase(),
        style: GoogleFonts.manrope(
          fontSize: 15,
          fontWeight: FontWeight.w900,
          color: Colors.white,
        ),
      ),
    );
  }

  void _openInAppChat(String recipientId, String recipientName, ProcurementOrder order) {
    final convId = 'conv_order_${order.id.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_')}';
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => B2BChatScreen(
          appState: appState,
          recipientId: recipientId,
          initialRecipientName: recipientName,
          contextTitle: 'Order ${order.orderNumber} • ${order.productName}',
          conversationId: convId,
        ),
      ),
    );
  }

  Future<void> _callContact(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri.parse('tel:$cleanPhone');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      Clipboard.setData(ClipboardData(text: phone));
      if (mounted) {
        ProfessionalFeedback.showInfo(context, title: 'Phone Number Copied', message: '$phone copied to clipboard.');
      }
    }
  }

  Future<void> _openWhatsApp(String phone, String name, ProcurementOrder order) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final formattedPhone = cleanPhone.startsWith('91') ? cleanPhone : '91$cleanPhone';
    final text = 'Hello $name, I am contacting you regarding Purchase Order ${order.orderNumber} for ${order.productName} (${formatInr(order.totalPrice)}).';
    final url = 'https://wa.me/$formattedPhone?text=${Uri.encodeComponent(text)}';
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      Clipboard.setData(ClipboardData(text: phone));
      if (mounted) {
        ProfessionalFeedback.showInfo(context, title: 'WhatsApp Contact', message: 'Unable to open WhatsApp. Copied $phone.');
      }
    }
  }

  Future<void> _emailContact(String email, String name, ProcurementOrder order) async {
    final subject = 'Purchase Order ${order.orderNumber} - ${order.productName}';
    final body = '''Hello $name,

I am writing regarding Purchase Order ${order.orderNumber} placed on ${order.placedAt.day}/${order.placedAt.month}/${order.placedAt.year}.

Equipment: ${order.productName}
Quantity: ${order.quantity} ${order.unit}
Total Value: ${formatInr(order.totalPrice)}
Hospital: ${order.hospitalName}
Current Status: ${order.stage.title}

Please share the latest update.

Best regards,
${appState.currentUser?.name ?? 'MED TECH Institutional Procurement'}''';

    final uri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {
        'subject': subject,
        'body': body,
      },
    );
    try {
      await launchUrl(uri);
    } catch (_) {
      Clipboard.setData(ClipboardData(text: email));
      if (mounted) {
        ProfessionalFeedback.showInfo(context, title: 'Email Copied', message: '$email copied to clipboard.');
      }
    }
  }

  Future<void> _shareOrderDetails(String phone, String name, ProcurementOrder order) async {
    final subtotal = order.totalPrice;
    final grandTotal = subtotal * 1.12;
    final text = '''*MED TECH Official Institutional Purchase Order*
━━━━━━━━━━━━━━━━━━━━
*PO Reference:* ${order.orderNumber}
*Invoice No:* ${order.resolvedInvoiceNumber}
*Equipment:* ${order.productName}
*Quantity:* ${order.quantity} ${order.unit}
*Total Value:* ${formatInr(grandTotal)} (Incl. 12% GST)
*Hospital (Buyer):* ${order.hospitalName}
*Supplier (Vendor):* ${order.vendorName}
*Current Stage:* ${order.stage.title}
*Carrier:* ${order.carrier ?? 'Pending dispatch'}
*Tracking No:* ${order.trackingNumber ?? 'Pending'}
━━━━━━━━━━━━━━━━━━━━
Contact Desk: $name ($phone)''';

    final url = 'https://wa.me/?text=${Uri.encodeComponent(text)}';
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      Clipboard.setData(ClipboardData(text: text));
      if (mounted) {
        ProfessionalFeedback.showSuccess(context, title: 'PO Details Copied', message: 'Order summary copied to clipboard for sharing.');
      }
    }
  }

  void _openInvoicePdfScreen(BuildContext context, ProcurementOrder order) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => InvoicePdfScreen(order: order),
      ),
    );
  }

  Future<void> _downloadInvoicePdf(BuildContext context, ProcurementOrder order) async {
    try {
      final savedPath = await InvoicePdfService.instance.downloadOrSavePdf(order);
      if (context.mounted) {
        if (savedPath != null) {
          _showFeedbackIfNoNotification(
            context,
            title: '📥 Invoice Downloaded to Device',
            message: 'Saved to File Manager > Downloads > ${order.resolvedInvoiceNumber}.pdf',
          );
        } else {
          ProfessionalFeedback.showInfo(
            context,
            title: 'PDF Generated',
            message: 'Invoice ${order.resolvedInvoiceNumber}.pdf ready.',
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ProfessionalFeedback.showError(
          context,
          title: 'Download Failed',
          message: 'Unable to save PDF: $e',
        );
      }
    }
  }

  // ───────────────────────── Sections ─────────────────────────

  String _nextStepText(ProcurementOrder o) {
    if (appState.isVendor) {
      switch (o.stage) {
        case OrderStage.placed:
          return 'Review the order and accept it to begin fulfilment.';
        case OrderStage.accepted:
          return 'Start processing to prepare the equipment.';
        case OrderStage.processing:
          return 'Dispatch the shipment once it is packed and tested.';
        case OrderStage.shipped:
          return 'Mark the order delivered once it is handed over at the hospital.';
        case OrderStage.delivered:
          return 'Waiting for the hospital to confirm receipt.';
        case OrderStage.completed:
          return 'Order completed. Payment follows the agreed terms.';
      }
    }
    switch (o.stage) {
      case OrderStage.placed:
        return 'Waiting for the vendor to accept your order.';
      case OrderStage.accepted:
        return 'Vendor accepted. Processing will start shortly.';
      case OrderStage.processing:
        return 'The vendor is preparing your equipment.';
      case OrderStage.shipped:
        return 'On its way. Shipment details are below.';
      case OrderStage.delivered:
        return 'Delivered. Please inspect the goods and confirm receipt.';
      case OrderStage.completed:
        return 'Delivery confirmed. Order completed.';
    }
  }

  LinearGradient _stageGradient(OrderStage stage) {
    switch (stage) {
      case OrderStage.placed:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D9488), Color(0xFF0F766E)],
        );
      case OrderStage.accepted:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0284C7), Color(0xFF0369A1)],
        );
      case OrderStage.processing:
      case OrderStage.shipped:
      case OrderStage.delivered:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D9488), Color(0xFF0F766E)],
        );
      case OrderStage.completed:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF059669), Color(0xFF047857)],
        );
    }
  }

  Widget _statusHero(ProcurementOrder o) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: _stageGradient(o.stage),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: (o.stage == OrderStage.placed || o.stage == OrderStage.processing || o.stage == OrderStage.shipped || o.stage == OrderStage.delivered
                ? AppTheme.careTeal
                : orderStageColor(o.stage)).withValues(alpha: 0.28),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  orderStageIcon(o.stage),
                  size: 24,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  o.stage.title,
                  style: GoogleFonts.manrope(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _nextStepText(o),
            style: GoogleFonts.manrope(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.92),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.22),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order value',
                        style: GoogleFonts.manrope(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.82),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        formatInr(o.totalPrice),
                        style: GoogleFonts.manrope(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 34,
                  color: Colors.white.withValues(alpha: 0.25),
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        o.isClosed ? 'Delivered' : 'Expected delivery',
                        style: GoogleFonts.manrope(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.82),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        formatDate(o.isClosed ? (o.stageTimes[OrderStage.completed] ?? o.expectedDelivery) : o.expectedDelivery),
                        style: GoogleFonts.manrope(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.manrope(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: AppTheme.midnightNavy,
            ),
          ),
          const SizedBox(height: 11),
          child,
        ],
      ),
    );
  }

  Widget _summary(ProcurementOrder o) {
    return Column(
      children: [
        _row('Equipment', o.productName),
        _row('Quantity', '${o.quantity} ${o.unit}'),
        _row('Unit price', formatInr(o.unitPrice)),
        _row('Total', formatInr(o.totalPrice), emphasize: true),
        const Divider(height: 24),
        _row(appState.isVendor ? 'Hospital' : 'Vendor', appState.isVendor ? o.hospitalName : '${o.vendorName}\n${o.vendorLocation}'),
        _row('Deliver to', o.deliveryAddress),
        _row('Warranty', '${o.warrantyMonths} months'),
        _row('Payment terms', o.paymentTerms),
        if (o.poReference != null) _row('PO reference', o.poReference!),
        _row('Placed on', formatDateTime(o.placedAt)),
      ],
    );
  }

  Widget _shipment(ProcurementOrder o) {
    final dispatched = o.stageTimes[OrderStage.shipped];
    return Column(
      children: [
        _row('Carrier', o.carrier ?? '—'),
        _row('Tracking no.', o.trackingNumber ?? '—'),
        if (dispatched != null) _row('Dispatched', formatDateTime(dispatched)),
      ],
    );
  }

  Widget _row(String label, String value, {bool emphasize = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108,
            child: Text(label, style: GoogleFonts.manrope(fontSize: 12.5, color: AppTheme.mutedSlate)),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: emphasize
                  ? GoogleFonts.manrope(fontSize: 17, fontWeight: FontWeight.w900, color: AppTheme.careTealDark)
                  : GoogleFonts.manrope(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.inkTeal, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  final ProcurementOrder order;

  const _Timeline({required this.order});

  @override
  Widget build(BuildContext context) {
    const stages = OrderStage.values;
    return Column(
      children: [
        for (final s in stages)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 30,
                  child: Column(
                    children: [
                      _node(s),
                      if (s != stages.last)
                        Expanded(
                          child: Container(
                            width: 2.5,
                            margin: const EdgeInsets.symmetric(vertical: 2),
                            decoration: BoxDecoration(
                              color: s.index < order.stage.index ? AppTheme.careTeal : AppTheme.borderGrey,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: s == stages.last ? 0 : 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.title,
                          style: GoogleFonts.manrope(
                            fontSize: 14,
                            fontWeight: s.index <= order.stage.index ? FontWeight.w800 : FontWeight.w600,
                            color: s.index <= order.stage.index ? AppTheme.inkTeal : AppTheme.lightSlate,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          s.description,
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            height: 1.4,
                            color: s.index <= order.stage.index ? AppTheme.mutedSlate : AppTheme.lightSlate,
                          ),
                        ),
                        if (order.stageTimes[s] != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            formatDateTime(order.stageTimes[s] ?? DateTime.now()),
                            style: GoogleFonts.manrope(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.careTealDark),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _node(OrderStage s) {
    final reached = s.index <= order.stage.index;
    final current = s == order.stage && !order.isClosed;
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: reached ? AppTheme.careTeal : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: reached ? AppTheme.careTeal : AppTheme.borderGrey, width: 2),
        boxShadow: current ? [BoxShadow(color: AppTheme.careTeal.withValues(alpha: 0.35), blurRadius: 10, spreadRadius: 2)] : const [],
      ),
      child: Icon(
        reached && !current ? Icons.check_rounded : orderStageIcon(s),
        size: 15,
        color: reached ? Colors.white : AppTheme.lightSlate,
      ),
    );
  }
}

class _DispatchSheet extends StatefulWidget {
  final ProcurementOrder order;
  final void Function(String carrier, String trackingNumber) onDispatch;

  const _DispatchSheet({required this.order, required this.onDispatch});

  @override
  State<_DispatchSheet> createState() => _DispatchSheetState();
}

class _DispatchSheetState extends State<_DispatchSheet> {
  static const _carriers = ['BlueDart Medical Freight', 'Gati Express', 'DTDC Healthcare Logistics', 'Vendor Own Fleet'];

  String _carrier = _carriers.first;
  late final TextEditingController _tracking =
      TextEditingController(text: 'TRK${DateTime.now().millisecondsSinceEpoch % 100000000}');

  @override
  void dispose() {
    _tracking.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 20),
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
          const SizedBox(height: 18),
          Text('Dispatch order', style: GoogleFonts.manrope(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.inkTeal)),
          const SizedBox(height: 4),
          Text(
            '${widget.order.orderNumber} • ${widget.order.productName}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.manrope(fontSize: 12.5, color: AppTheme.mutedSlate),
          ),
          const SizedBox(height: 20),
          Text('Carrier', style: GoogleFonts.manrope(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.inkTeal)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _carrier,
            isExpanded: true,
            decoration: _decoration(Icons.local_shipping_outlined),
            items: [for (final c in _carriers) DropdownMenuItem(value: c, child: Text(c))],
            onChanged: (v) => setState(() => _carrier = v ?? _carrier),
          ),
          const SizedBox(height: 16),
          Text('Tracking number', style: GoogleFonts.manrope(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.inkTeal)),
          const SizedBox(height: 8),
          TextField(controller: _tracking, decoration: _decoration(Icons.qr_code_2_rounded)),
          const SizedBox(height: 22),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.careTeal,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () {
                final tracking = _tracking.text.trim();
                if (tracking.isEmpty) return;
                Navigator.pop(context);
                widget.onDispatch(_carrier, tracking);
              },
              icon: const Icon(Icons.local_shipping_rounded, size: 20),
              label: Text('Confirm Dispatch', style: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _decoration(IconData icon) {
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppTheme.borderGrey));
    return InputDecoration(
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      prefixIcon: Icon(icon, size: 20, color: AppTheme.careTeal),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(borderSide: const BorderSide(color: AppTheme.careTeal, width: 2)),
    );
  }
}

class _OtpVerificationSheet extends StatefulWidget {
  final ProcurementOrder order;
  final AppState appState;

  const _OtpVerificationSheet({required this.order, required this.appState});

  @override
  State<_OtpVerificationSheet> createState() => _OtpVerificationSheetState();
}

class _OtpVerificationSheetState extends State<_OtpVerificationSheet> {
  final List<TextEditingController> _controllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _enteredOtp => _controllers.map((c) => c.text.trim()).join();

  Future<void> _verify() async {
    final otp = _enteredOtp;
    if (otp.length < 4) {
      setState(() => _errorMessage = 'Please enter all 4 digits of the delivery PIN');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final success = await widget.appState.verifyDeliveryOtp(widget.order.id, otp);
      if (success) {
        if (mounted) {
          Navigator.pop(context);
          if (!FcmNotificationService.instance.isNotificationAvailable) {
            ProfessionalFeedback.showSuccess(
              context,
              title: 'Delivery Handover Confirmed!',
              message: 'Order ${widget.order.orderNumber} successfully verified via PIN and marked complete.',
            );
          }
        }
      } else {
        if (mounted) {
          setState(() {
            _errorMessage = 'Invalid PIN. Please ask hospital receiving desk to confirm.';
            _isSubmitting = false;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Verification error. Please retry.';
          _isSubmitting = false;
        });
      }
    }
  }

  void _onDigitChanged(int index, String value) {
    if (value.length > 1) {
      final clean = value.replaceAll(RegExp(r'\D'), '');
      for (int i = 0; i < clean.length && (index + i) < 4; i++) {
        _controllers[index + i].text = clean[i];
      }
      final next = (index + clean.length).clamp(0, 3);
      _focusNodes[next].requestFocus();
      if (_enteredOtp.length == 4) {
        _verify();
      }
      return;
    }

    if (value.isNotEmpty) {
      if (index < 3) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
        if (_enteredOtp.length == 4) {
          _verify();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 24),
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
              decoration: BoxDecoration(color: const Color(0xFFCBD5E1), borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.deepTeal.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.verified_user_rounded, color: AppTheme.deepTeal, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Verify Delivery Handover PIN',
                      style: GoogleFonts.manrope(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.midnightNavy,
                      ),
                    ),
                    Text(
                      '${widget.order.orderNumber} • ${widget.order.hospitalName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(fontSize: 12, color: AppTheme.mutedSlate),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, color: AppTheme.mutedSlate, size: 22),
                tooltip: 'Cancel',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                splashRadius: 20,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Ask the hospital receiving manager for the 4-digit PIN displayed on their order tracking screen.',
            style: GoogleFonts.manrope(fontSize: 12.5, height: 1.45, color: const Color(0xFF475569)),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                SizedBox(
                  width: 58,
                  height: 64,
                  child: TextField(
                    controller: _controllers[i],
                    focusNode: _focusNodes[i],
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    maxLength: 1,
                    autofocus: i == 0,
                    style: GoogleFonts.manrope(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF0F766E),
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      filled: true,
                      fillColor: const Color(0xFFF0FDFA),
                      contentPadding: EdgeInsets.zero,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: _errorMessage != null ? Colors.red : const Color(0xFF0D9488),
                          width: 1.5,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: _errorMessage != null ? Colors.red : const Color(0xFF0D9488),
                          width: 1.5,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppTheme.deepTeal, width: 2),
                      ),
                    ),
                    onChanged: (v) => _onDigitChanged(i, v),
                  ),
                ),
              ],
            ],
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline_rounded, size: 15, color: Colors.red),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.red,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppTheme.brandGradient,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.careTeal.withValues(alpha: 0.32),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _verify,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                      )
                    : Text(
                        'Verify & Complete Delivery',
                        style: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w800),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.phone_rounded, size: 13, color: AppTheme.mutedSlate),
              const SizedBox(width: 5),
              Text(
                'Hospital Receiving Desk: ${widget.order.resolvedBuyerPhone}',
                style: GoogleFonts.manrope(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppTheme.mutedSlate),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


