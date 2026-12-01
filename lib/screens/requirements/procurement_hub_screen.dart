import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../orders/orders_screen.dart';
import '../vendor/vendor_requirements_screen.dart';
import 'buyer_requirements_screen.dart';
import 'request_quote_sheet.dart';

/// "Requirements" tab: Central Procurement Desk where Hospital Buyers manage RFQs & quotations,
/// and Medical Vendors discover tender opportunities and fulfill accepted orders.
class ProcurementHubScreen extends StatefulWidget {
  final AppState appState;
  final Function(int tabIndex) onNavigateToTab;

  const ProcurementHubScreen({
    super.key,
    required this.appState,
    required this.onNavigateToTab,
  });

  @override
  State<ProcurementHubScreen> createState() => _ProcurementHubScreenState();
}

class _ProcurementHubScreenState extends State<ProcurementHubScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  AppState get _state => widget.appState;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this, initialIndex: _state.hubTab);
    _tabs.addListener(() {
      _state.rememberHubTab(_tabs.index);
      if (mounted) setState(() {});
    });
    _state.addListener(_syncTab);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.appState.syncWithBackend();
    });
  }

  void _syncTab() {
    if (mounted && _tabs.index != _state.hubTab) {
      _tabs.animateTo(_state.hubTab);
      setState(() {});
    }
  }

  @override
  void dispose() {
    _state.removeListener(_syncTab);
    _tabs.dispose();
    super.dispose();
  }

  void _openNewRfq(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RequestQuoteSheet(appState: _state),
    );
  }

  @override
  Widget build(BuildContext context) {
    final actionable = _state.actionableOrderCount;
    final isVendor = _state.isVendor;
    final reqCount = isVendor ? _state.requirements.length : _state.buyerRequirements.length;
    final ordersCount = _state.myOrders.length;

    return PopScope(
      canPop: _tabs.index == 0,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) return;
        if (_tabs.index != 0) {
          _tabs.animateTo(0);
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.lightBg,
        body: Column(
        children: [
          // Professional B2B Header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedBuilder(
                            animation: _tabs.animation ?? _tabs,
                            builder: (context, _) {
                              final currentIdx = (_tabs.animation?.value ?? _tabs.index.toDouble()).round();
                              final isOrders = currentIdx == 1;
                              return Text(
                                isOrders
                                    ? (isVendor ? 'Purchase Orders' : 'My Orders')
                                    : (isVendor ? 'Hospital Tenders' : 'Requirements'),
                                style: GoogleFonts.manrope(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.navyHeader,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    // Quick "+ New RFQ" button for buyer
                    if (!isVendor) ...[
                      const SizedBox(width: 10),
                      Container(
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: AppTheme.loginButtonGradient,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.deepTeal.withValues(alpha: 0.25),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => _openNewRfq(context),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                                  const SizedBox(width: 4),
                                  Text(
                                    'New RFQ',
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
                  ],
                ),
                const SizedBox(height: 14),

                // Apple/Material 3 styled Pill Segmented Bar
                Container(
                  height: 44,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: TabBar(
                    controller: _tabs,
                    onTap: (index) {
                      _state.rememberHubTab(index);
                    },
                    dividerColor: Colors.transparent,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      gradient: AppTheme.loginButtonGradient,
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.deepTeal.withValues(alpha: 0.28),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    labelColor: Colors.white,
                    unselectedLabelColor: const Color(0xFF475569),
                    labelStyle: GoogleFonts.manrope(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                    unselectedLabelStyle: GoogleFonts.manrope(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                    tabs: [
                      Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isVendor ? Icons.assignment_outlined : Icons.request_quote_outlined,
                              size: 15,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                isVendor ? 'Tenders' : 'Requirements',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: _tabs.index == 0
                                    ? Colors.white.withValues(alpha: 0.25)
                                    : const Color(0xFFE2E8F0),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$reqCount',
                                style: GoogleFonts.manrope(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: _tabs.index == 0 ? Colors.white : AppTheme.darkSlate,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.local_shipping_outlined, size: 15),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                'Orders',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: actionable > 0
                                    ? AppTheme.statusDanger
                                    : (_tabs.index == 1
                                        ? Colors.white.withValues(alpha: 0.25)
                                        : const Color(0xFFE2E8F0)),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                actionable > 0 ? '$actionable' : '$ordersCount',
                                style: GoogleFonts.manrope(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: (_tabs.index == 1 || actionable > 0)
                                      ? Colors.white
                                      : AppTheme.darkSlate,
                                ),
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
          ),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                isVendor
                    ? VendorRequirementsScreen(appState: _state)
                    : BuyerRequirementsScreen(
                        appState: _state,
                        onNavigateToTab: widget.onNavigateToTab,
                      ),
                OrdersScreen(appState: _state),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
}
