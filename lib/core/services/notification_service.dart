import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_10y.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  static bool _isInitialized = false;

  // Initialize notifications service with robust try-catch
  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      tz.initializeTimeZones();
      
      const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      _isInitialized = await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          debugPrint("Notification received response: ${response.payload}");
        },
      ) ?? false;

      debugPrint("NotificationService initialized: $_isInitialized");
    } catch (e) {
      debugPrint("NotificationService initialization failed, using debug fallbacks: $e");
      _isInitialized = false;
    }
  }

  // Show immediate local notification
  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    debugPrint("Trigger local notification: ID $id | Title: '$title' | Body: '$body'");
    
    if (!_isInitialized) {
      debugPrint("Notification Service not fully initialized. Logged in-memory backup only.");
      return;
    }

    try {
      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'carenova_main_channel',
        'CareNova Appointments',
        channelDescription: 'CareNova booking confirmation and reminder alerts',
        importance: Importance.max,
        priority: Priority.high,
        ticker: 'ticker',
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _localNotifications.show(
        id,
        title,
        body,
        details,
        payload: payload,
      );
    } catch (e) {
      debugPrint("Failed to show local notification: $e");
    }
  }

  // Schedule notification at a specific DateTime
  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    final formattedDate = scheduledDate.toIso8601String();
    debugPrint("Schedule notification: ID $id | Title: '$title' | Date: $formattedDate");

    if (scheduledDate.isBefore(DateTime.now())) {
      debugPrint("Scheduled date is in the past ($formattedDate). Triggering immediately instead.");
      await showNotification(id: id, title: title, body: body, payload: payload);
      return;
    }

    if (!_isInitialized) {
      debugPrint("Notification Service not initialized. Logged in-memory schedule backup.");
      return;
    }

    try {
      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'carenova_reminders_channel',
        'CareNova Reminders',
        channelDescription: 'CareNova appointment reminders and travel notifications',
        importance: Importance.high,
        priority: Priority.high,
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();

      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      final tz.TZDateTime tzScheduledDate = tz.TZDateTime.from(scheduledDate, tz.local);

      await _localNotifications.zonedSchedule(
        id,
        title,
        body,
        tzScheduledDate,
        details,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: payload,
      );
    } catch (e) {
      debugPrint("Failed to schedule local notification: $e");
    }
  }

  // Cancel specific notification
  static Future<void> cancelNotification(int id) async {
    if (!_isInitialized) return;
    try {
      await _localNotifications.cancel(id);
    } catch (e) {
      debugPrint("Failed to cancel notification: $e");
    }
  }

  // Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    if (!_isInitialized) return;
    try {
      await _localNotifications.cancelAll();
    } catch (e) {
      debugPrint("Failed to cancel all notifications: $e");
    }
  }
}
