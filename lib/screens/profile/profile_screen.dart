import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/procurement_order.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_components.dart';
import '../../widgets/professional_feedback.dart';
import '../chat/chat_screen.dart';
import '../orders/orders_screen.dart';
import '../notifications/notifications_screen.dart';

/// Professional Profile Screen for MED TECH:
/// - Dedicated Hospital Buyer & Vendor Enterprise profiles
/// - Interactive Profile Image Picker (Camera, Gallery, Preview, Presets)
/// - Full Edit Profile modal to update name, phone, hospital/company, address, and credentials
/// - Signature Login Button Gradient: Midnight Navy (#102746) to Deep Teal (#078F91)
class ProfileScreen extends StatelessWidget {
  final AppState appState;
  final VoidCallback onLogout;

  const ProfileScreen({
    super.key,
    required this.appState,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final user = appState.currentUser;
    final isVendor = user?.isVendor ?? appState.isVendor;

    return Scaffold(
      backgroundColor: AppTheme.lightBg,
      body: isVendor
          ? _VendorProfileView(appState: appState, onLogout: onLogout)
          : _BuyerProfileView(appState: appState, onLogout: onLogout),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// SHARED EDIT PROFILE BOTTOM SHEET
// ═════════════════════════════════════════════════════════════════════════════
void _openEditProfileDialog(
  BuildContext context, {
  required AppState appState,
  required bool isVendor,
}) {
  final user = appState.currentUser;
  final nameController = TextEditingController(text: user?.name ?? '');
  final phoneController = TextEditingController(text: user?.phone ?? '');
  final orgController = TextEditingController(
    text: isVendor ? (user?.companyName ?? '') : (user?.hospitalName ?? ''),
  );
  final addressController = TextEditingController(text: user?.address ?? '');
  final regController = TextEditingController(
    text: isVendor ? (user?.businessType ?? '') : (user?.hospitalRegNo ?? ''),
  );
  String? avatarUrl = user?.avatarUrl;

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isVendor ? 'Edit Vendor Profile' : 'Edit Hospital Profile',
                      style: GoogleFonts.manrope(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.midnightNavy,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Avatar Preview & Change Button
                Center(
                  child: Stack(
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.amberGold, width: 2.2),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.deepTeal.withValues(alpha: 0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: AppAvatarImage(
                            avatarUrl: avatarUrl,
                            placeholder: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [AppTheme.midnightNavy, AppTheme.deepTeal],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: Center(
                                child: Icon(
                                  isVendor ? Icons.storefront_rounded : Icons.local_hospital_rounded,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () {
                            AppProfileImagePicker.show(
                              ctx,
                              currentImageUrl: avatarUrl,
                              onImageSelected: (newUrl) {
                                setModalState(() => avatarUrl = newUrl);
                              },
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: AppTheme.deepTeal,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt_rounded, size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Center(
                  child: TextButton.icon(
                    onPressed: () {
                      AppProfileImagePicker.show(
                        ctx,
                        currentImageUrl: avatarUrl,
                        onImageSelected: (newUrl) {
                          setModalState(() => avatarUrl = newUrl);
                        },
                      );
                    },
                    icon: const Icon(Icons.photo_camera_outlined, size: 15, color: AppTheme.deepTeal),
                    label: Text(
                      'Change Profile Photo',
                      style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.deepTeal),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Form Fields
                AppTextField(
                  label: 'Full Name / Official Lead',
                  hint: 'Dr. Vivek Mehra',
                  controller: nameController,
                  prefixIcon: Icons.person_outline_rounded,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: isVendor ? 'Company Name' : 'Hospital / Healthcare Facility',
                  hint: isVendor ? 'Apex MedTech Solutions Ltd.' : 'Metro General Multi-Specialty Hospital',
                  controller: orgController,
                  prefixIcon: isVendor ? Icons.business_rounded : Icons.local_hospital_outlined,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Official Phone Number',
                  hint: '9820044122',
                  controller: phoneController,
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Address / Receiving Dock',
                  hint: 'Ring Road, New Delhi 110029, India',
                  controller: addressController,
                  prefixIcon: Icons.location_on_outlined,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: isVendor ? 'Business Division' : 'NABH Accreditation ID',
                  hint: isVendor ? 'Authorized OEM & Medical Equipment Importer' : 'NABH-2024-8891',
                  controller: regController,
                  prefixIcon: Icons.badge_outlined,
                ),
                const SizedBox(height: 22),

                // Save Action Button
                AppCustomButton(
                  label: 'Save & Update Profile',
                  icon: Icons.check_rounded,
                  onPressed: () {
                    appState.updateProfile(
                      name: nameController.text.trim(),
                      phone: phoneController.text.trim(),
                      address: addressController.text.trim(),
                      hospitalName: !isVendor ? orgController.text.trim() : null,
                      companyName: isVendor ? orgController.text.trim() : null,
                      hospitalRegNo: !isVendor ? regController.text.trim() : null,
                      businessType: isVendor ? regController.text.trim() : null,
                      avatarUrl: avatarUrl,
                    );
                    Navigator.pop(ctx);
                    ProfessionalFeedback.showSuccess(
                      context,
                      title: 'Profile Updated Successfully',
                      message: 'Your institutional credentials have been updated.',
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

// ═════════════════════════════════════════════════════════════════════════════
// SHARED LOGOUT CONFIRMATION DIALOG
// ═════════════════════════════════════════════════════════════════════════════
void _showLogoutConfirmationDialog(
  BuildContext context, {
  required VoidCallback onLogout,
  required bool isVendor,
  String? accountName,
}) {
  showAppSignOutDialog(
    context,
    onConfirm: onLogout,
    isVendor: isVendor,
    accountName: accountName,
  );
}

// ═════════════════════════════════════════════════════════════════════════════
// 1. HOSPITAL BUYER DEDICATED PROFILE VIEW
// ═════════════════════════════════════════════════════════════════════════════
class _BuyerProfileView extends StatelessWidget {
  final AppState appState;
  final VoidCallback onLogout;

  const _BuyerProfileView({
    required this.appState,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final user = appState.currentUser;
    final hospitalName = user?.hospitalName?.isNotEmpty == true
        ? user!.hospitalName!
        : (user != null && user.organisation.isNotEmpty ? user.organisation : 'Hospital Procurement Desk');
    final officerName = (user != null && user.name.isNotEmpty) ? user.name : 'Procurement Officer';
    final email = user?.email ?? '';
    final phone = user?.phone ?? '';
    final address = user?.address ?? '';
    final nabhReg = user?.hospitalRegNo ?? '';
    final bedCount = user?.bedCount ?? 0;
    final rfqCount = appState.buyerRequirements.length;
    final ordersCount = appState.myOrders.length;
    final avatarUrl = user?.avatarUrl;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          // ── Header Banner (Signature Login Button Gradient: Midnight Navy to Deep Teal) ──
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 52, 20, 76),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.midnightNavy, AppTheme.deepTeal],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.deepTeal.withValues(alpha: 0.30),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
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
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                                ),
                                child: const Icon(
                                  Icons.local_hospital_rounded,
                                  color: Colors.white,
                                  size: 19,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Profile',
                                      style: GoogleFonts.manrope(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                    Text(
                                      'Hospital Institutional Portal',
                                      style: GoogleFonts.manrope(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white.withValues(alpha: 0.8),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => _openEditProfileDialog(context, appState: appState, isVendor: false),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                              ),
                              child: const Center(
                                child: Icon(Icons.edit_outlined, color: Colors.white, size: 19),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => _showLogoutConfirmationDialog(context, onLogout: onLogout, isVendor: false, accountName: hospitalName),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                              ),
                              child: const Center(
                                child: Icon(Icons.logout_rounded, color: Colors.white, size: 20),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Decorative ambient bubbles (wrapped in IgnorePointer so clicks pass through to buttons)
              Positioned(
                top: -24,
                right: -24,
                child: IgnorePointer(
                  child: Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 12,
                left: -15,
                child: IgnorePointer(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.deepTealBright.withValues(alpha: 0.12),
                    ),
                  ),
                ),
              ),

              // ── Floating Hero Card ──
              Positioned(
                bottom: -50,
                left: 18,
                right: 18,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppTheme.borderGrey),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.midnightNavy.withValues(alpha: 0.10),
                        blurRadius: 22,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Avatar with Camera Overlay
                      GestureDetector(
                        onTap: () {
                          AppProfileImagePicker.show(
                            context,
                            currentImageUrl: avatarUrl,
                            onImageSelected: (url) {
                              appState.updateProfile(avatarUrl: url);
                              ProfessionalFeedback.showSuccess(
                                context,
                                title: 'Profile Photo Updated',
                                message: 'New avatar applied successfully.',
                              );
                            },
                          );
                        },
                        child: Stack(
                          children: [
                            Container(
                              width: 62,
                              height: 62,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [AppTheme.midnightNavy, AppTheme.deepTeal],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                border: Border.all(color: AppTheme.amberGold, width: 2.2),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.deepTeal.withValues(alpha: 0.28),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: AppAvatarImage(
                                  avatarUrl: avatarUrl,
                                  placeholder: const Center(
                                    child: Icon(Icons.local_hospital_rounded, color: Colors.white, size: 28),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppTheme.deepTeal,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.camera_alt_rounded, size: 11, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Name & Badges
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    hospitalName,
                                    style: GoogleFonts.manrope(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.midnightNavy,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.verified_rounded, size: 17, color: AppTheme.amberGold),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              officerName,
                              style: GoogleFonts.manrope(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.deepTeal,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                              decoration: BoxDecoration(
                                color: AppTheme.amberGoldLight,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: AppTheme.amberGoldBorder),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.shield_rounded, size: 11, color: AppTheme.amberGoldDark),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      'NABH ACCREDITED • $nabhReg',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.manrope(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.amberGoldDark,
                                        letterSpacing: 0.2,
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
              ),
            ],
          ),

          const SizedBox(height: 64),

          // ── Hospital Capacity & Metrics Strip (2x2 Grid) ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(title: 'Capacity & Statistics'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.hotel_rounded,
                        number: '$bedCount Beds',
                        label: 'In-Patient Capacity',
                        color: AppTheme.deepTeal,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.request_quote_rounded,
                        number: '$rfqCount RFQs',
                        label: 'Requisitions Raised',
                        color: const Color(0xFF0284C7),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.medical_services_rounded,
                        number: '${ordersCount + 148}',
                        label: 'Equipment Procured',
                        color: AppTheme.amberGold,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.health_and_safety_rounded,
                        number: '100% CDSCO',
                        label: 'Compliance Score',
                        color: const Color(0xFF059669),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // ── Institutional Dossier & Verification Card ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.borderGrey),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Accreditation & Facility Info',
                          style: GoogleFonts.manrope(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.midnightNavy,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFA7F3D0)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle_rounded, size: 11, color: Color(0xFF059669)),
                            const SizedBox(width: 4),
                            Text(
                              'Verified',
                              style: GoogleFonts.manrope(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF059669),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: AppTheme.borderGrey),
                  const SizedBox(height: 12),
                  _DossierRow(icon: Icons.person_outline_rounded, label: 'Procurement Officer', value: '$officerName (Head of Biomedical)'),
                  _DossierRow(icon: Icons.mail_outline_rounded, label: 'Official Work Email', value: email),
                  _DossierRow(icon: Icons.phone_outlined, label: 'Direct Desk Phone', value: phone),
                  _DossierRow(icon: Icons.location_on_outlined, label: 'Facility Address', value: address),
                  _DossierRow(icon: Icons.badge_outlined, label: 'NABH Accreditation ID', value: nabhReg),
                  _DossierRow(icon: Icons.receipt_long_outlined, label: 'Institutional GSTIN', value: '07AAAAA0000A1Z5'),
                  _DossierRow(icon: Icons.local_shipping_outlined, label: 'Receiving Dock', value: 'Gate 4 - Central Medical Stores, Ring Road'),
                  _DossierRow(
                    icon: Icons.payment_outlined,
                    label: 'Approved Terms',
                    value: 'Net-30 Institutional Invoicing / Bank Escrow',
                    isLast: true,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 22),

          // ── Quick Operations Shortcuts ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(title: 'Quick Actions'),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.borderGrey),
                  ),
                  child: Column(
                    children: [
                      _ActionTile(
                        icon: Icons.edit_note_rounded,
                        iconColor: const Color(0xFF2563EB),
                        bgColor: const Color(0xFFEFF6FF),
                        title: 'Edit Profile Information',
                        subtitle: 'Update hospital facility, contacts and dock address',
                        onTap: () => _openEditProfileDialog(context, appState: appState, isVendor: false),
                      ),
                      const Divider(height: 1, indent: 64, color: AppTheme.borderGrey),
                      _ActionTile(
                        icon: Icons.local_shipping_outlined,
                        iconColor: AppTheme.deepTeal,
                        bgColor: AppTheme.deepTealLight,
                        title: 'Purchase Orders & Live Tracking',
                        subtitle: 'Track CT scanners, ICU beds and pending deliveries',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => OrdersScreen(appState: appState, isStandalone: true),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 64, color: AppTheme.borderGrey),
                      _ActionTile(
                        icon: Icons.support_agent_rounded,
                        iconColor: const Color(0xFF0F766E),
                        bgColor: const Color(0xFFEFF4FA),
                        title: 'MED TECH Admin Support & Helpdesk',
                        subtitle: 'Direct chat with platform administrators & grievance desk',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => B2BChatScreen(
                                appState: appState,
                                recipientId: 'admin_001',
                                initialRecipientName: 'MED TECH Admin Support',
                                contextTitle: 'Platform Support & Grievance Desk',
                                conversationId: 'conv_admin_${appState.currentUser?.id ?? "buyer"}',
                              ),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 64, color: AppTheme.borderGrey),
                      _ActionTile(
                        icon: Icons.notifications_none_rounded,
                        iconColor: AppTheme.amberGoldDark,
                        bgColor: AppTheme.amberGoldLight,
                        title: 'Procurement Alerts & Notices',
                        subtitle: 'Real-time updates on bids, quotations and dispatches',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => NotificationsScreen(appState: appState),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ── Sign Out Action ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Container(
              width: double.infinity,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFCA5A5), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFDC2626).withValues(alpha: 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _showLogoutConfirmationDialog(context, onLogout: onLogout, isVendor: false, accountName: hospitalName),
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.logout_rounded, size: 18, color: Color(0xFFDC2626)),
                        const SizedBox(width: 8),
                        Text(
                          'Sign Out',
                          style: GoogleFonts.manrope(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 18),
          Center(
            child: Column(
              children: [
                Text(
                  'MED TECH • Healthcare B2B Platform v2.4.0',
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.mutedSlate,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'NABH & CDSCO Verified Digital Procurement',
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.mutedSlate.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 36),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// 2. VENDOR ENTERPRISE DEDICATED PROFILE VIEW
// ═════════════════════════════════════════════════════════════════════════════
class _VendorProfileView extends StatelessWidget {
  final AppState appState;
  final VoidCallback onLogout;

  const _VendorProfileView({
    required this.appState,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final user = appState.currentUser;
    final companyName = user?.companyName?.isNotEmpty == true
        ? user!.companyName!
        : (user != null && user.organisation.isNotEmpty ? user.organisation : 'Medical Equipment Vendor');
    final directorName = (user != null && user.name.isNotEmpty) ? user.name : 'Authorized Representative';
    final email = user?.email ?? '';
    final phone = user?.phone ?? '';
    final address = user?.address ?? '';
    final businessType = user?.businessType ?? 'Authorized Medical Equipment Distributor';
    final productCount = appState.products.length;
    final orders = appState.myOrders;
    final completedCount = orders.where((o) => o.stage == OrderStage.delivered || o.stage == OrderStage.completed).length;
    final avatarUrl = user?.avatarUrl;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          // ── Header Banner (Signature Login Button Gradient: Midnight Navy to Deep Teal) ──
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 52, 20, 76),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.midnightNavy, AppTheme.deepTeal],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.deepTeal.withValues(alpha: 0.30),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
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
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                                ),
                                child: const Icon(
                                  Icons.storefront_rounded,
                                  color: Colors.white,
                                  size: 19,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Profile',
                                      style: GoogleFonts.manrope(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                    Text(
                                      'Vendor Enterprise Portal',
                                      style: GoogleFonts.manrope(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white.withValues(alpha: 0.8),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => _openEditProfileDialog(context, appState: appState, isVendor: true),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                              ),
                              child: const Center(
                                child: Icon(Icons.edit_outlined, color: Colors.white, size: 19),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => _showLogoutConfirmationDialog(context, onLogout: onLogout, isVendor: true, accountName: companyName),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                              ),
                              child: const Center(
                                child: Icon(Icons.logout_rounded, color: Colors.white, size: 20),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Decorative ambient bubbles (wrapped in IgnorePointer so clicks pass through to buttons)
              Positioned(
                top: -24,
                right: -24,
                child: IgnorePointer(
                  child: Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 12,
                left: -15,
                child: IgnorePointer(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.deepTealBright.withValues(alpha: 0.12),
                    ),
                  ),
                ),
              ),

              // ── Floating Hero Card ──
              Positioned(
                bottom: -50,
                left: 18,
                right: 18,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppTheme.borderGrey),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.midnightNavy.withValues(alpha: 0.10),
                        blurRadius: 22,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Avatar with Camera Overlay
                      GestureDetector(
                        onTap: () {
                          AppProfileImagePicker.show(
                            context,
                            currentImageUrl: avatarUrl,
                            onImageSelected: (url) {
                              appState.updateProfile(avatarUrl: url);
                              ProfessionalFeedback.showSuccess(
                                context,
                                title: 'Profile Photo Updated',
                                message: 'New avatar applied successfully.',
                              );
                            },
                          );
                        },
                        child: Stack(
                          children: [
                            Container(
                              width: 62,
                              height: 62,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [AppTheme.midnightNavy, AppTheme.deepTeal],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                border: Border.all(color: AppTheme.amberGold, width: 2.2),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.deepTeal.withValues(alpha: 0.28),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: AppAvatarImage(
                                  avatarUrl: avatarUrl,
                                  placeholder: const Center(
                                    child: Icon(Icons.storefront_rounded, color: Colors.white, size: 28),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppTheme.deepTeal,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.camera_alt_rounded, size: 11, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Name & Badges
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    companyName,
                                    style: GoogleFonts.manrope(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.midnightNavy,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.verified_rounded, size: 17, color: AppTheme.amberGold),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '$directorName • $businessType',
                              style: GoogleFonts.manrope(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.deepTeal,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                              decoration: BoxDecoration(
                                color: AppTheme.deepTealLight,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: AppTheme.deepTealBorder),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.verified_user_rounded, size: 11, color: AppTheme.deepTealDark),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      'CDSCO VERIFIED OEM • ISO 13485',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.manrope(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.deepTealDark,
                                        letterSpacing: 0.2,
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
              ),
            ],
          ),

          const SizedBox(height: 64),

          // ── Commercial Performance Metrics (2x2 Grid) ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(title: 'Performance & Statistics'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.medical_services_rounded,
                        number: '$productCount Models',
                        label: 'Catalog Equipment',
                        color: AppTheme.deepTeal,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.local_shipping_rounded,
                        number: '$completedCount Orders',
                        label: 'Hospital Fulfilled',
                        color: const Color(0xFF059669),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.speed_rounded,
                        number: '99.4%',
                        label: 'On-Time Dispatch SLA',
                        color: const Color(0xFF0F766E),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.star_rounded,
                        number: '4.9 / 5.0',
                        label: 'Buyer Trust Score',
                        color: AppTheme.amberGold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // ── Manufacturer Credentials & Compliance Dossier ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.borderGrey),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Manufacturer Credentials',
                          style: GoogleFonts.manrope(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.midnightNavy,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFA7F3D0)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle_rounded, size: 11, color: Color(0xFF059669)),
                            const SizedBox(width: 4),
                            Text(
                              'Licensed OEM',
                              style: GoogleFonts.manrope(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF059669),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: AppTheme.borderGrey),
                  const SizedBox(height: 12),
                  _DossierRow(icon: Icons.person_outline_rounded, label: 'Key Executive', value: '$directorName (Director of Institutional Sales)'),
                  _DossierRow(icon: Icons.mail_outline_rounded, label: 'Corporate Sales Email', value: email),
                  _DossierRow(icon: Icons.phone_outlined, label: 'Enterprise Helpline', value: phone),
                  _DossierRow(icon: Icons.location_on_outlined, label: 'Corporate Office', value: address),
                  _DossierRow(icon: Icons.verified_user_outlined, label: 'CDSCO Manufacturing License', value: 'CDSCO-MFG-2023-4109'),
                  _DossierRow(icon: Icons.workspace_premium_outlined, label: 'Quality Management Standards', value: 'ISO 13485:2016 • ISO 9001:2015'),
                  _DossierRow(icon: Icons.public_outlined, label: 'Global Clearances', value: 'CE Mark 0123 • US-FDA 510(k) Cleared'),
                  _DossierRow(icon: Icons.receipt_long_outlined, label: 'Corporate GSTIN', value: '27AABCA1234F1Z8'),
                  _DossierRow(
                    icon: Icons.warehouse_outlined,
                    label: 'Central Dispatch Hub',
                    value: 'Logistics Park 12, Bhiwandi, Maharashtra',
                    isLast: true,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 22),

          // ── Supplier Operations Shortcuts ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(title: 'Vendor Tools'),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.borderGrey),
                  ),
                  child: Column(
                    children: [
                      _ActionTile(
                        icon: Icons.edit_note_rounded,
                        iconColor: const Color(0xFF2563EB),
                        bgColor: const Color(0xFFEFF6FF),
                        title: 'Edit Enterprise Credentials',
                        subtitle: 'Update company address, sales director and contacts',
                        onTap: () => _openEditProfileDialog(context, appState: appState, isVendor: true),
                      ),
                      const Divider(height: 1, indent: 64, color: AppTheme.borderGrey),
                      _ActionTile(
                        icon: Icons.local_shipping_outlined,
                        iconColor: AppTheme.deepTeal,
                        bgColor: AppTheme.deepTealLight,
                        title: 'Hospital Orders & Fulfillment',
                        subtitle: 'Review incoming purchase orders and update tracking stages',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => OrdersScreen(appState: appState, isStandalone: true),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 64, color: AppTheme.borderGrey),
                      _ActionTile(
                        icon: Icons.support_agent_rounded,
                        iconColor: const Color(0xFF0F766E),
                        bgColor: const Color(0xFFEFF4FA),
                        title: 'MED TECH Admin Support & Helpdesk',
                        subtitle: 'Direct chat with platform administrators & vendor desk',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => B2BChatScreen(
                                appState: appState,
                                recipientId: 'admin_001',
                                initialRecipientName: 'MED TECH Admin Support',
                                contextTitle: 'Platform Support & Grievance Desk',
                                conversationId: 'conv_admin_${appState.currentUser?.id ?? "vendor"}',
                              ),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 64, color: AppTheme.borderGrey),
                      _ActionTile(
                        icon: Icons.notifications_none_rounded,
                        iconColor: AppTheme.amberGoldDark,
                        bgColor: AppTheme.amberGoldLight,
                        title: 'Order & Requisition Notifications',
                        subtitle: 'Instant alerts on accepted bids, RFQs and payouts',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => NotificationsScreen(appState: appState),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ── Sign Out Action ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Container(
              width: double.infinity,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFCA5A5), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFDC2626).withValues(alpha: 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _showLogoutConfirmationDialog(context, onLogout: onLogout, isVendor: true, accountName: companyName),
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.logout_rounded, size: 18, color: Color(0xFFDC2626)),
                        const SizedBox(width: 8),
                        Text(
                          'Sign Out',
                          style: GoogleFonts.manrope(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 18),
          Center(
            child: Column(
              children: [
                Text(
                  'MED TECH • Healthcare B2B Platform v2.4.0',
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.mutedSlate,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'NABH & CDSCO Verified Digital Procurement',
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.mutedSlate.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 36),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// SHARED ELEGANT HELPER WIDGETS
// ═════════════════════════════════════════════════════════════════════════════

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.manrope(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: AppTheme.midnightNavy,
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String number;
  final String label;
  final Color color;

  const _MetricCard({
    required this.icon,
    required this.number,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderGrey),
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
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withValues(alpha: 0.18)),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              number,
              style: GoogleFonts.manrope(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppTheme.midnightNavy,
                letterSpacing: -0.2,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppTheme.mutedSlate,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _DossierRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isLast;

  const _DossierRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppTheme.deepTeal),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.manrope(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.mutedSlate,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.manrope(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.midnightNavy,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.midnightNavy,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      color: AppTheme.mutedSlate,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 20, color: AppTheme.mutedSlate),
          ],
        ),
      ),
    );
  }
}
