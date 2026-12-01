import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../chat/chat_screen.dart';
import '../orders/order_detail_screen.dart';
import '../requirements/procurement_hub_screen.dart';
import '../../services/med_tech_api_service.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_components.dart';

class NotificationsScreen extends StatefulWidget {
  final AppState appState;

  const NotificationsScreen({super.key, required this.appState});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    MedTechApiService.instance.fetchNotifications().then((notifs) {
      if (notifs != null && mounted) {
        widget.appState.notifications
          ..clear()
          ..addAll(notifs);
        setState(() {});
      }
    });
  }

  void _onNotificationTap(AppNotification notif) {
    if (!notif.isRead) {
      setState(() => notif.isRead = true);
      MedTechApiService.instance.markNotificationRead(notif.id);
    }

    final type = notif.type?.toLowerCase();
    final refId = notif.referenceId;

    if (type == 'order' && refId != null && refId.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OrderDetailScreen(appState: widget.appState, orderId: refId),
        ),
      );
    } else if (type == 'quotation' || type == 'requirement') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProcurementHubScreen(
            appState: widget.appState,
            onNavigateToTab: (_) {},
          ),
        ),
      );
    } else if (type == 'chat') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => B2BChatScreen(
            appState: widget.appState,
            conversationId: refId,
            contextTitle: 'Chat',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifications = widget.appState.notifications;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) return;
        Navigator.of(context).pop();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppCustomAppBar(
          title: 'Notifications',
          actions: [
            if (notifications.any((n) => !n.isRead))
              IconButton(
                tooltip: 'Mark All as Read',
                icon: const Icon(Icons.done_all_rounded, color: AppTheme.deepTeal, size: 20),
                onPressed: () {
                  widget.appState.markAllNotificationsAsRead();
                  setState(() {});
                },
              ),
          ],
        ),
        body: notifications.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.notifications_none_rounded, size: 54, color: AppTheme.lightSlate),
                    const SizedBox(height: 12),
                    Text(
                      'No notifications yet',
                      style: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notif = notifications[index];
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _onNotificationTap(notif),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: notif.isRead ? Colors.white : const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: notif.isRead ? const Color(0xFFE2E8F0) : AppTheme.deepTeal.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: notif.color.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(notif.icon, color: notif.color, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          notif.title,
                                          style: GoogleFonts.manrope(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: AppTheme.darkSlate,
                                          ),
                                        ),
                                      ),
                                      if (!notif.isRead)
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                            color: AppTheme.deepTeal,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    notif.message,
                                    style: GoogleFonts.manrope(
                                      fontSize: 11.5,
                                      color: AppTheme.mutedSlate,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${notif.timestamp.hour.toString().padLeft(2, '0')}:${notif.timestamp.minute.toString().padLeft(2, '0')} • Today',
                                    style: GoogleFonts.manrope(fontSize: 10, color: AppTheme.lightSlate),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

