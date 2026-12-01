import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../firebase_options.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/orders/order_detail_screen.dart';
import '../screens/requirements/procurement_hub_screen.dart';
import '../state/app_state.dart';
import 'med_tech_api_service.dart';

/// Top-level background message handler required by Firebase Messaging.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (_) {}
}

class FcmNotificationService {
  FcmNotificationService._();
  static final FcmNotificationService instance = FcmNotificationService._();

  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  FirebaseMessaging? get _fcm {
    try {
      if (Firebase.apps.isNotEmpty) {
        return FirebaseMessaging.instance;
      }
    } catch (_) {}
    return null;
  }

  static const String channelId = 'medtech_alerts_v3';
  static const String channelName = 'MED TECH Alerts';
  static const String channelDescription = 'Critical hospital tenders, quotation responses & dispatch alerts';

  AppState? _appState;
  GlobalKey<NavigatorState>? _navigatorKey;
  bool _initialized = false;
  String? _cachedFcmToken;

  String? get fcmToken => _cachedFcmToken;
  bool get isSupported => kIsWeb || Platform.isAndroid || Platform.isIOS || Platform.isMacOS;

  /// Initialize Firebase Cloud Messaging & Local Notifications.
  Future<void> initialize({
    required AppState appState,
    required GlobalKey<NavigatorState> navigatorKey,
  }) async {
    _appState = appState;
    _navigatorKey = navigatorKey;

    if (_initialized) return;

    try {
      // 1. Initialize Firebase if not already initialized
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }

      final fcm = _fcm;
      if (fcm == null) {
        debugPrint('[FCM] Firebase messaging instance is null');
        return;
      }
      debugPrint('[FCM] Initialized successfully for project: ${Firebase.app().options.projectId}');

      if (kIsWeb) {
        // On Flutter Web: in local development/Chrome, FCM push token generation requires a Web VAPID key
        // and production SW hosting. Live in-app alerts and notifications are synced via REST API.
        _initialized = true;
        debugPrint('[FCM] Web client initialized (in-app notifications mode).');
        return;
      }

      // 2. Request Notification Permissions (Android 13+ & iOS)
      await requestPermissions();

      // 3. Initialize Local Notifications for Foreground heads-up display
      await _initializeLocalNotifications();

      // 4. Set Foreground notification presentation options (iOS / macOS only)
      if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS)) {
        await fcm.setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
      }

      // 5. Register background handler (Android & iOS native only; Web uses firebase-messaging-sw.js)
      if (!kIsWeb) {
        FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      }

      // 6. Listen to foreground messages
      FirebaseMessaging.onMessage.listen(_onForegroundMessage);

      // 7. Handle notification click when app is opened from background
      FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpenedApp);

      // 8. Check if app was opened from terminated state via notification
      final initialMessage = await fcm.getInitialMessage();
      if (initialMessage != null) {
        _handleNotificationNavigation(initialMessage.data);
      }

      _initialized = true;

      // 9. Fetch device token, immediately sync with backend, & listen for token refresh
      try {
        // ignore: deprecated_member_use
        _cachedFcmToken = await fcm.getToken();
        debugPrint('[FCM] Registered device token: $_cachedFcmToken');
        if (_cachedFcmToken != null && _cachedFcmToken!.isNotEmpty) {
          await syncTokenWithBackend();
        }
      } catch (tokenErr) {
        debugPrint('[FCM] Token acquisition notice: $tokenErr');
      }

      // ignore: deprecated_member_use
      fcm.onTokenRefresh.listen((newToken) {
        _cachedFcmToken = newToken;
        debugPrint('[FCM] Token refreshed: $_cachedFcmToken');
        syncTokenWithBackend();
      });
    } catch (e, stack) {
      debugPrint('[FCM] Initialization error: $e\n$stack');
    }
  }

  /// Request push notification permissions.
  Future<bool> requestPermissions() async {
    if (kIsWeb) return true;
    try {
      final fcm = _fcm;
      if (fcm == null) return false;
      final settings = await fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );
      return settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    } catch (_) {
      return false;
    }
  }

  /// Synchronize the device FCM token with the NestJS backend.
  Future<bool> syncTokenWithBackend() async {
    if (kIsWeb) return true;
    try {
      final fcm = _fcm;
      if ((_cachedFcmToken == null || _cachedFcmToken!.isEmpty) && fcm != null) {
        try {
          // ignore: deprecated_member_use
          _cachedFcmToken = await fcm.getToken();
        } catch (e) {
          debugPrint('[FCM] Token sync acquisition notice: $e');
        }
      }
      final currentUserId = _appState?.currentUser?.id;
      debugPrint('[FCM] Syncing device token: $_cachedFcmToken for user: $currentUserId');
      if (_cachedFcmToken != null && _cachedFcmToken!.isNotEmpty) {
        final ok = await MedTechApiService.instance.registerFcmToken(
          _cachedFcmToken!,
          userId: currentUserId,
        );
        debugPrint('[FCM] Token sync result: $ok');
        return ok;
      }
    } catch (e) {
      debugPrint('[FCM] Error in syncTokenWithBackend: $e');
    }
    return false;
  }

  /// Remove device token on logout.
  Future<void> clearTokenOnLogout() async {
    try {
      await MedTechApiService.instance.deleteFcmToken();
      _cachedFcmToken = null;
      if (!kIsWeb) {
        final fcm = _fcm;
        if (fcm != null) {
          // ignore: deprecated_member_use
          await fcm.deleteToken();
        }
      }
    } catch (_) {}
  }

  /// Initialize local notification channels & tap handler.
  Future<void> _initializeLocalNotifications() async {
    try {
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
      );

      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          if (response.payload != null && response.payload!.isNotEmpty) {
            try {
              final data = jsonDecode(response.payload!) as Map<String, dynamic>;
              _handleNotificationNavigation(data);
            } catch (_) {}
          }
        },
      );

      // Create High-Priority Android Notification Channel with Native Device Notification Sound
      const androidChannel = AndroidNotificationChannel(
        channelId,
        channelName,
        description: channelDescription,
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        enableLights: false,
      );

      final androidImplementation = _localNotifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (androidImplementation != null) {
        // Delete legacy channels so Android registers the fresh channel with native device sound
        try {
          await androidImplementation.deleteNotificationChannel('medtech_notifications');
          await androidImplementation.deleteNotificationChannel('medtech_alerts_v2');
        } catch (_) {}
        await androidImplementation.createNotificationChannel(androidChannel);
      }
    } catch (_) {}
  }

  NotificationDetails get _notificationDetails => const NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDescription,
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: Color(0xFF0C8A84),
          playSound: true,
          enableVibration: true,
          enableLights: false,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
        macOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

  bool get isNotificationAvailable {
    if (kIsWeb) return false;
    try {
      if (Platform.environment.containsKey('FLUTTER_TEST')) return false;
    } catch (_) {}
    return true;
  }

  /// Displays a real heads-up system notification banner with sound and tactile haptics.
  Future<bool> showLocalNotification({
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      if (Platform.environment.containsKey('FLUTTER_TEST')) return false;
    } catch (_) {}

    // Play system chime and haptic feedback
    try {
      SystemSound.play(SystemSoundType.alert);
      HapticFeedback.mediumImpact();
    } catch (_) {}

    if (!_initialized) {
      await _initializeLocalNotifications();
    }

    try {
      await _localNotifications.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        _notificationDetails,
        payload: data != null ? jsonEncode(data) : null,
      );
      return true;
    } catch (e) {
      debugPrint('Local notification primary error: $e, displaying with fallback configuration...');
      try {
        const fallbackDetails = NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            channelName,
            channelDescription: channelDescription,
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            color: Color(0xFF0C8A84),
            playSound: true,
            enableVibration: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        );
        await _localNotifications.show(
          DateTime.now().millisecondsSinceEpoch ~/ 1000,
          title,
          body,
          fallbackDetails,
          payload: data != null ? jsonEncode(data) : null,
        );
        return true;
      } catch (err) {
        debugPrint('[FCM] Fallback local notification failed: $err');
        return false;
      }
    }
  }

  /// Triggered when a push notification is received while the app is in the FOREGROUND.
  Future<void> _onForegroundMessage(RemoteMessage message) async {
    // 1. Sync live in-app notifications and badge count
    _appState?.syncWithBackend();

    final notification = message.notification;
    final data = message.data;

    final title = notification?.title ?? data['title'] ?? 'MED TECH Alert';
    final body = notification?.body ?? data['body'] ?? '';

    // 2. Display heads-up banner with sound & haptics
    await showLocalNotification(
      title: title,
      body: body,
      data: data,
    );
  }

  /// Triggered when the user taps on a notification from the system tray.
  void _onMessageOpenedApp(RemoteMessage message) {
    _handleNotificationNavigation(message.data);
  }

  /// Deep linking: Route user to the appropriate screen according to payload type.
  void _handleNotificationNavigation(Map<String, dynamic> data) {
    final nav = _navigatorKey?.currentState;
    if (nav == null || _appState == null) return;

    final type = data['type']?.toString().toLowerCase();
    final id = data['orderId']?.toString() ??
        data['requirementId']?.toString() ??
        data['conversationId']?.toString() ??
        data['id']?.toString();

    if (type == 'order' && id != null && id.isNotEmpty) {
      nav.push(
        MaterialPageRoute(
          builder: (_) => OrderDetailScreen(appState: _appState!, orderId: id),
        ),
      );
    } else if ((type == 'quotation' || type == 'requirement') && id != null) {
      nav.push(
        MaterialPageRoute(
          builder: (_) => ProcurementHubScreen(
            appState: _appState!,
            onNavigateToTab: (_) {},
          ),
        ),
      );
    } else if (type == 'chat' && id != null) {
      nav.push(
        MaterialPageRoute(
          builder: (_) => B2BChatScreen(
            appState: _appState!,
            conversationId: id,
            contextTitle: 'Chat',
          ),
        ),
      );
    } else {
      nav.push(
        MaterialPageRoute(
          builder: (_) => NotificationsScreen(appState: _appState!),
        ),
      );
    }
  }
}
