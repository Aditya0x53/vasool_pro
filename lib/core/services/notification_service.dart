import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/utils/formatters.dart';

enum NotificationType { dueReminder, missedPayment, general }

/// Local notifications + FCM token management for VASOOL PRO.
class NotificationService {
  NotificationService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const _androidChannelId = 'vasool_pro_alerts';
  static const _androidChannelName = 'VASOOL PRO Alerts';
  static const _androidChannelDescription =
      'Payment due reminders and collection alerts';

  bool _initialized = false;
  String? _fcmToken;

  bool get isInitialized => _initialized;
  String? get fcmToken => _fcmToken;

  Future<void> initialize() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    await _createAndroidChannel();
    await _requestPermissions();
    await _refreshFcmToken();

    _initialized = true;
  }

  Future<void> _createAndroidChannel() async {
    const channel = AndroidNotificationChannel(
      _androidChannelId,
      _androidChannelName,
      description: _androidChannelDescription,
      importance: Importance.high,
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<void> _requestPermissions() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    await FirebaseMessaging.instance.requestPermission();
  }

  /// FCM token placeholder — stores token for future server registration.
  Future<String?> _refreshFcmToken() async {
    try {
      _fcmToken = await FirebaseMessaging.instance.getToken();
      if (kDebugMode) {
        debugPrint('[NotificationService] FCM token: $_fcmToken');
      }
      return _fcmToken;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[NotificationService] FCM token unavailable: $e');
      }
      return null;
    }
  }

  Future<String?> getFcmToken() => _refreshFcmToken();

  NotificationDetails _details(NotificationType type) {
    final android = AndroidNotificationDetails(
      _androidChannelId,
      _androidChannelName,
      channelDescription: _androidChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      color: AppColors.primary,
      icon: '@mipmap/ic_launcher',
      styleInformation: const DefaultStyleInformation(true, true),
    );

    const ios = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    return NotificationDetails(android: android, iOS: ios);
  }

  int _notificationId(String key) => key.hashCode.abs() % 2147483647;

  Future<void> showNotification({
    required String title,
    required String body,
    NotificationType type = NotificationType.general,
    String? payload,
  }) async {
    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      _details(type),
      payload: payload,
    );
  }

  Future<void> scheduleDueReminder({
    required String customerId,
    required String customerName,
    required double amount,
    required DateTime dueDate,
  }) async {
    final id = _notificationId('due_${customerId}_${dueDate.toIso8601String()}');
    final scheduled = tz.TZDateTime.from(dueDate, tz.local);

    if (scheduled.isBefore(tz.TZDateTime.now(tz.local))) return;

    await _plugin.zonedSchedule(
      id,
      'கட்டண நினைவூட்டல்',
      '$customerName — ${CurrencyFormatter.format(amount)} செலுத்த வேண்டிய தேதி ${DateFormatter.display(dueDate)}',
      scheduled,
      _details(NotificationType.dueReminder),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: 'due_reminder:$customerId',
    );
  }

  Future<void> scheduleMissedPaymentAlert({
    required String customerId,
    required String customerName,
    required double amount,
    required DateTime missedDate,
  }) async {
    final id =
        _notificationId('missed_${customerId}_${missedDate.toIso8601String()}');
    final alertTime = missedDate.add(const Duration(hours: 9));

    await _plugin.zonedSchedule(
      id,
      'தவறிய கட்டணம்',
      '$customerName — ${CurrencyFormatter.format(amount)} கட்டணம் ${DateFormatter.display(missedDate)} அன்று தவறியுள்ளது',
      tz.TZDateTime.from(alertTime, tz.local),
      _details(NotificationType.missedPayment),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: 'missed_payment:$customerId',
    );
  }

  Future<void> cancelReminder(String customerId, DateTime dueDate) async {
    final id = _notificationId('due_${customerId}_${dueDate.toIso8601String()}');
    await _plugin.cancel(id);
  }

  Future<void> cancelAll() => _plugin.cancelAll();

  void _onNotificationTapped(NotificationResponse response) {
    if (kDebugMode) {
      debugPrint('[NotificationService] Tapped payload: ${response.payload}');
    }
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});
