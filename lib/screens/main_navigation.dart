import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/auth/auth_state.dart';
import '../bloc/marketplace/marketplace_bloc.dart';
import '../bloc/marketplace/marketplace_event.dart';
import '../models/user_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/curved_bubble_nav_bar.dart';
import '../widgets/med_tech_logo.dart';
import 'dashboard/hospital_dashboard.dart';
import 'marketplace/marketplace_screen.dart';
import 'requirements/procurement_hub_screen.dart';
import 'vendor/vendor_dashboard_screen.dart';
import 'vendor/vendor_products_screen.dart';
import 'profile/profile_screen.dart';
import 'notifications/notifications_screen.dart';

class MainNavigationShell extends StatefulWidget {
  final AppState appState;
  final VoidCallback onLogout;

  const MainNavigationShell({
    super.key,
    required this.appState,
    required this.onLogout,
  });

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;
  final List<int> _tabHistory = [0];
  DateTime? _lastBackPressTime;

  @override
  void initState() {
    super.initState();
    widget.appState.addListener(_onAppStateChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.appState.syncWithBackend();
    });
  }

  void _onAppStateChanged() {
    if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<MarketplaceBloc>().add(
                SetCatalogDataEvent(widget.appState.products, widget.appState.categories),
              );
        }
      });
    }
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onAppStateChanged);
    super.dispose();
  }

  void _navigateToTab(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _tabHistory.remove(index);
      _tabHistory.add(_currentIndex);
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) => BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        final role = authState.currentRole;
        final user = authState.user ?? widget.appState.currentUser;

        final List<_NavItem> navItems = _getNavItemsForRole(role);

        if (_currentIndex >= navItems.length) {
          _currentIndex = 0;
          _tabHistory.clear();
          _tabHistory.add(0);
        }

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (bool didPop, dynamic result) async {
            if (didPop) return;

            // 1. If any modal sheet, dialog, or sub-route is active, pop it
            final navigator = Navigator.of(context);
            if (navigator.canPop()) {
              navigator.pop();
              return;
            }

            // 2. If tab history has previous tabs, step back
            while (_tabHistory.isNotEmpty) {
              final prevTab = _tabHistory.removeLast();
              if (prevTab != _currentIndex && prevTab < navItems.length) {
                setState(() => _currentIndex = prevTab);
                return;
              }
            }

            // 3. If not on the Home root tab, return to Home
            if (_currentIndex != 0) {
              setState(() => _currentIndex = 0);
              return;
            }

            // 4. Double back to exit on Home tab
            final now = DateTime.now();
            if (_lastBackPressTime == null ||
                now.difference(_lastBackPressTime!) > const Duration(seconds: 2)) {
              _lastBackPressTime = now;
              ScaffoldMessenger.of(context).removeCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Press back again to exit MED TECH',
                        style: GoogleFonts.manrope(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  backgroundColor: AppTheme.midnightNavy,
                  behavior: SnackBarBehavior.floating,
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  duration: const Duration(seconds: 2),
                ),
              );
              return;
            }

            // Exits cleanly if pressed again within 2 seconds
            await SystemNavigator.pop();
          },
          child: Scaffold(
            backgroundColor: AppTheme.lightBg,
            appBar: ((_currentIndex == 0 && role == UserRole.buyer) || _currentIndex == 3)
                ? null
                : _buildTopAppBar(context, user, role),
            body: navItems[_currentIndex].builder(context),
            bottomNavigationBar: CurvedBubbleNavBar(
              currentIndex: _currentIndex,
              onTap: _navigateToTab,
              activeColor: AppTheme.deepTeal,
              inactiveColor: AppTheme.mutedSlate,
              backgroundColor: Colors.white,
              items: navItems.map((item) {
                return CurvedBubbleNavBarItem(
                  icon: item.icon,
                  activeIcon: item.activeIcon,
                  label: item.title,
                  badgeCount: item.badgeCount,
                );
              }).toList(),
            ),
          ),
        );
      },
      ),
    );
  }

  PreferredSizeWidget _buildTopAppBar(BuildContext context, AppUser? user, UserRole role) {
    final isVendor = role == UserRole.vendor;

    return AppBar(
      titleSpacing: 16,
      backgroundColor: Colors.white,
      elevation: 0,
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, color: AppTheme.borderGrey),
      ),
      title: Row(
        children: [
          const MedTechEmblem(size: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'MED TECH',
                  style: GoogleFonts.manrope(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.darkSlate,
                    letterSpacing: -0.2,
                  ),
                ),
                Text(
                  isVendor
                      ? (user?.companyName ?? user?.organisation ?? 'Medical Vendor')
                      : (user?.hospitalName ?? user?.organisation ?? 'Hospital Procurement'),
                  style: GoogleFonts.manrope(
                    fontSize: 10.5,
                    color: AppTheme.mutedSlate,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        // Notifications Modal Button
        IconButton(
          icon: Badge(
            isLabelVisible: widget.appState.unreadNotificationsCount > 0,
            label: Text('${widget.appState.unreadNotificationsCount}'),
            backgroundColor: AppTheme.statusDanger,
            child: const Icon(Icons.notifications_none_outlined, size: 22, color: AppTheme.deepTeal),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => NotificationsScreen(appState: widget.appState),
              ),
            );
          },
        ),

        // User Avatar Button (Only shown on Vendor Home; hidden on Categories, Requirements, and Buyer screens)
        if (role == UserRole.vendor && _currentIndex == 0)
          Padding(
            padding: const EdgeInsets.only(right: 14.0, left: 2),
            child: GestureDetector(
              onTap: () => _navigateToTab(3),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: AppTheme.techMedicalCyan.withValues(alpha: 0.15),
                child: Text(
                  (user != null && user.name.isNotEmpty)
                      ? user.name.substring(0, 1).toUpperCase()
                      : 'V',
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.techMedicalCyan,
                  ),
                ),
              ),
            ),
          )
        else
          const SizedBox(width: 8),
      ],
    );
  }

  List<_NavItem> _getNavItemsForRole(UserRole role) {
    if (role == UserRole.vendor) {
      // Vendor Bottom Navigation:
      // Home | Requirements | Products | Profile (4 Items)
      return [
        _NavItem(
          title: 'Home',
          icon: Icons.dashboard_outlined,
          activeIcon: Icons.dashboard_rounded,
          builder: (context) => VendorDashboardScreen(appState: widget.appState, onNavigateToTab: _navigateToTab),
        ),
        _NavItem(
          title: 'Requirements',
          icon: Icons.assignment_outlined,
          activeIcon: Icons.assignment_rounded,
          badgeCount: widget.appState.actionableOrderCount,
          builder: (context) => ProcurementHubScreen(appState: widget.appState, onNavigateToTab: _navigateToTab),
        ),
        _NavItem(
          title: 'Products',
          icon: Icons.inventory_2_outlined,
          activeIcon: Icons.inventory_2_rounded,
          builder: (context) => VendorProductsScreen(appState: widget.appState),
        ),
        _NavItem(
          title: 'Profile',
          icon: Icons.person_outline_rounded,
          activeIcon: Icons.person_rounded,
          builder: (context) => ProfileScreen(
            appState: widget.appState,
            onLogout: () {
              context.read<AuthBloc>().add(SignOutEvent());
              widget.appState.logout();
              widget.onLogout();
            },
          ),
        ),
      ];
    } else {
      // Buyer Bottom Navigation:
      // Home | Categories | Requirements | Profile (4 Items)
      return [
        _NavItem(
          title: 'Home',
          icon: Icons.home_outlined,
          activeIcon: Icons.home_rounded,
          builder: (context) => HospitalDashboard(appState: widget.appState, onNavigateToTab: _navigateToTab),
        ),
        _NavItem(
          title: 'Categories',
          icon: Icons.grid_view_outlined,
          activeIcon: Icons.grid_view_rounded,
          builder: (context) => MarketplaceScreen(appState: widget.appState, onNavigateToTab: _navigateToTab),
        ),
        _NavItem(
          title: 'Requirements',
          icon: Icons.assignment_outlined,
          activeIcon: Icons.assignment_rounded,
          badgeCount: widget.appState.actionableOrderCount,
          builder: (context) => ProcurementHubScreen(appState: widget.appState, onNavigateToTab: _navigateToTab),
        ),
        _NavItem(
          title: 'Profile',
          icon: Icons.person_outline_rounded,
          activeIcon: Icons.person_rounded,
          builder: (context) => ProfileScreen(
            appState: widget.appState,
            onLogout: () {
              context.read<AuthBloc>().add(SignOutEvent());
              widget.appState.logout();
              widget.onLogout();
            },
          ),
        ),
      ];
    }
  }
}

class _NavItem {
  final String title;
  final IconData icon;
  final IconData activeIcon;
  final WidgetBuilder builder;
  final int badgeCount;

  _NavItem({
    required this.title,
    required this.icon,
    required this.activeIcon,
    required this.builder,
    this.badgeCount = 0,
  });
}
