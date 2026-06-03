import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../models/food_item.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _notifications.initialize(settings);
  }

  Future<void> scheduleExpiryNotification(FoodItem item) async {
    final notifyDate = item.expiryDate.subtract(const Duration(days: 2));
    if (notifyDate.isBefore(DateTime.now())) return;

    final scheduledDate = tz.TZDateTime.from(notifyDate, tz.local);

    await _notifications.zonedSchedule(
      item.id.hashCode,
      '⚠️ ${item.name} is expiring soon!',
      '${item.name} expires in 2 days. Use it before it goes bad!',
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'expiry_channel',
          'Food Expiry Alerts',
          channelDescription: 'Alerts for soon-to-expire food items',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelNotification(String itemId) async {
    await _notifications.cancel(itemId.hashCode);
  }

  Future<void> scheduleAllNotifications(List<FoodItem> items) async {
    await _notifications.cancelAll();
    for (final item in items) {
      if (item.status != FoodStatus.expired) {
        await scheduleExpiryNotification(item);
      }
    }
  }
}