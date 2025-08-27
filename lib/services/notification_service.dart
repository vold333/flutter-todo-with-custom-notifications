import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<List<PendingNotificationRequest>> pending() => _plugin.pendingNotificationRequests();

  Future<void> init() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings);

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    // Android 13+ notifications permission (you already had this)
    await android?.requestNotificationsPermission();

    // Request exact alarms (Android 14+)
    final bool? granted = await android?.requestExactAlarmsPermission();
    if (granted != null && !granted) {
      // Optionally warn user
      debugPrint("Exact alarms permission denied. Repeating alarms may not work.");
    }
  }

  Future<void> scheduleNotification(
    int id,
    String title,
    String body,
    DateTime scheduled,
  ) async {
    final tzTime = tz.TZDateTime.from(scheduled, tz.local);

    // Check if it's a high-priority notification (based on ID or title/body logic)
    // We'll assume: if title contains "🔥", it's high priority
    final isHighPriority = title.contains("🔥");

    const String channelId = 'todo_channel';
    const String channelName = 'Tasks';
    const String channelDesc = 'Reminders and task alerts';

    // Create Android notification details with full flashy effects
    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDesc,
      importance: isHighPriority ? Importance.high : Importance.defaultImportance,
      priority: isHighPriority ? Priority.high : Priority.defaultPriority,
      playSound: true,
      ticker: 'New Task Alert',
      vibrationPattern: isHighPriority
          ? Int64List.fromList([0, 500, 250, 500]) // Vibrate-sleep-vibrate
          : null,
      ledColor: isHighPriority ? Colors.red : null,
      ledOnMs: 1000,
      ledOffMs: 500,
      enableLights: isHighPriority,
      visibility: NotificationVisibility.public,
      timeoutAfter: Duration(minutes: 2).inMilliseconds, // Auto-dismiss after 2 mins
      fullScreenIntent: isHighPriority, // Triggers full-screen alert if supported
      category: isHighPriority ? AndroidNotificationCategory.alarm : null,
    );

    final details = NotificationDetails(
      android: androidDetails,
    );

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tzTime,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: null,
    );
  }

  Future<void> cancelNotification(int id) async {
    await _plugin.cancel(id);
  }
}
