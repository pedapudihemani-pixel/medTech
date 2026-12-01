import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/procurement_order.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/app_components.dart';
import '../../widgets/order_widgets.dart';
import 'order_detail_screen.dart';

/// Orders list for the signed-in buyer or vendor, with a clear call-out for
/// orders that are waiting on their action.
class OrdersScreen extends StatefulWidget {
  final AppState appState;
  final bool isStandalone;

  const OrdersScreen({super.key, required this.appState, this.isStandalone = false});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  int _filter = 0; // 0 all, 1 placed, 2 shipped, 3 delivered, 4 completed

  AppState get _state => widget.appState;

  List<ProcurementOrder> get _visible {
    final all = _state.myOrders;
    switch (_filter) {
      case 1:
        return all.where((o) => o.stage == OrderStage.placed || o.stage == OrderStage.accepted).toList();
      case 2:
        return all.where((o) => o.stage == OrderStage.shipped || o.stage == OrderStage.processing).toList();
      case 3:
        return all.where((o) => o.stage == OrderStage.delivered).toList();
      case 4:
        return all.where((o) => o.stage == OrderStage.completed).toList();
      default:
        return all;
    }
  }

  String? _actionHint(ProcurementOrder o) {
    if (!_state.needsMyAction(o)) return null;
    if (_state.isVendor) {
      switch (o.stage) {
        case OrderStage.placed:
          return 'Accept this order';
        case OrderStage.accepted:
          return 'Start processing';
        case OrderStage.processing:
          return 'Dispatch the shipment';
        case OrderStage.shipped:
        case OrderStage.delivered:
          return 'Verify handover OTP & complete';
        default:
          return null;
      }
    }
    if (o.stage == OrderStage.shipped || o.stage == OrderStage.delivered) {
      return 'Delivery PIN: ${o.resolvedDeliveryOtp}';
    }
    return 'Confirm delivery';
  }

  @override
  Widget build(BuildContext context) {
    final orders = _visible;
    final all = _state.myOrders;
    final placedCount = all.where((o) => o.stage == OrderStage.placed || o.stage == OrderStage.accepted).length;
    final shippedCount = all.where((o) => o.stage == OrderStage.shipped || o.stage == OrderStage.processing).length;
    final deliveredCount = all.where((o) => o.stage == OrderStage.delivered).length;
    final completedCount = all.where((o) => o.stage == OrderStage.completed).length;
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    final isStandAloneRoute = widget.isStandalone || canPop;

    final content = Material(
      color: AppTheme.lightBg,
      child: Column(
        children: [
          // Filter Tabs: All, Order Placed, Shipped, Delivered, Completed
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _chip(0, 'All (${all.length})'),
                    _chip(1, 'Order Placed ($placedCount)'),
                    _chip(2, 'Shipped ($shippedCount)'),
                    _chip(3, 'Delivered ($deliveredCount)'),
                    _chip(4, 'Completed ($completedCount)'),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: orders.isEmpty
                ? _emptyState()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
                    physics: const BouncingScrollPhysics(),
                    itemCount: orders.length,
                    itemBuilder: (context, i) => _orderCard(orders[i]),
                  ),
          ),
        ],
      ),
    );

    if (isStandAloneRoute) {
      return Scaffold(
        backgroundColor: AppTheme.lightBg,
        appBar: const AppCustomAppBar(
          title: 'Purchase Orders & Tracking',
          subtitle: 'Live dispatch & delivery status',
        ),
        body: content,
      );
    }

    return content;
  }

  Widget _chip(int index, String label) {
    final selected = _filter == index;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _filter = index),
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
            child: Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? Colors.white : AppTheme.darkSlate,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(color: AppTheme.careTealLight, shape: BoxShape.circle),
              child: const Icon(Icons.local_shipping_outlined, size: 38, color: AppTheme.careTeal),
            ),
            const SizedBox(height: 16),
            Text(
              'No orders here yet',
              style: GoogleFonts.manrope(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.inkTeal),
            ),
            const SizedBox(height: 6),
            Text(
              _state.isVendor
                  ? 'Orders appear here when a hospital accepts one of your quotations.'
                  : 'Select a vendor quotation and place an order to start tracking it here.',
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(fontSize: 12.5, height: 1.45, color: AppTheme.mutedSlate),
            ),
          ],
        ),
      ),
    );
  }

  Widget _orderCard(ProcurementOrder o) {
    final hint = _actionHint(o);
    final counterpart = _state.isVendor ? o.hospitalName : o.vendorName;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hint != null ? AppTheme.deepTeal.withValues(alpha: 0.35) : const Color(0xFFE2E8F0),
          width: hint != null ? 1.2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OrderDetailScreen(
              appState: _state,
              orderId: o.id,
              initialOrder: o,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row 1: PO Number & Date on left, Status Badge on right
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        o.orderNumber,
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.midnightNavy,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formatDate(o.placedAt),
                        style: GoogleFonts.manrope(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.mutedSlate,
                        ),
                      ),
                    ],
                  ),
                  OrderStatusBadge(stage: o.stage),
                ],
              ),
              const SizedBox(height: 7),

              // Row 2: Product Name (Compact)
              Text(
                o.productName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.manrope(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.midnightNavy,
                ),
              ),
              const SizedBox(height: 3),

              // Row 3: Counterpart (Hospital / Vendor)
              Row(
                children: [
                  Icon(
                    _state.isVendor ? Icons.local_hospital_outlined : Icons.storefront_outlined,
                    size: 13,
                    color: AppTheme.mutedSlate,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      counterpart,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(
                        fontSize: 11.5,
                        color: AppTheme.mutedSlate,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),

              // Row 4: Progress Indicator
              OrderProgressBar(stage: o.stage),
              const SizedBox(height: 9),

              // Row 5: Units on left, Total Price on right
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '${o.quantity} ${o.unit} × ${formatInr(o.unitPrice)}',
                    style: GoogleFonts.manrope(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.mutedSlate,
                    ),
                  ),
                  Text(
                    formatInr(o.totalPrice),
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.deepTeal,
                    ),
                  ),
                ],
              ),

              // Row 6: Compact Action Banner
              if (hint != null) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDFA),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.deepTeal.withValues(alpha: 0.20)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.flash_on_rounded, size: 14, color: AppTheme.deepTeal),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          'Action needed: $hint',
                          style: GoogleFonts.manrope(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.deepTeal,
                          ),
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, size: 15, color: AppTheme.deepTeal),
                    ],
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

