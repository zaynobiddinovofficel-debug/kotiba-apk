import 'dart:convert';
import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../constants/app_constants.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _timeZoneReady = false;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) {
      return;
    }
    _ensureTimeZone();
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const initSettings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );
    await _createChannel();
    _initialized = true;
  }

  void _ensureTimeZone() {
    if (_timeZoneReady) {
      return;
    }
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Tashkent'));
    _timeZoneReady = true;
  }

  Future<void> _createChannel() async {
    const channel = AndroidNotificationChannel(
      'kotiba_reminders',
      AppConstants.notificationChannelName,
      description: AppConstants.notificationChannelDesc,
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<void> showReminder({
    required int id,
    required String title,
    String body = '',
    String? payload,
  }) async {
    await init();
    const androidDetails = AndroidNotificationDetails(
      'kotiba_reminders',
      AppConstants.notificationChannelName,
      channelDescription: AppConstants.notificationChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.reminder,
    );
    const details = NotificationDetails(android: androidDetails);
    await _plugin.show(
      id,
      title,
      body,
      details,
      payload: payload ?? _encodeReminderPayload(id, title, body),
    );
  }

  Future<void> scheduleReminder({
    required int id,
    required String title,
    String body = 'Vaqti keldi!',
    required DateTime scheduledAt,
  }) async {
    await init();
    _ensureTimeZone();

    final scheduleTime = tz.TZDateTime.from(
      scheduledAt.toLocal(),
      tz.local,
    );

    if (!scheduleTime.isAfter(tz.TZDateTime.now(tz.local))) {
      return;
    }

    const androidDetails = AndroidNotificationDetails(
      'kotiba_reminders',
      AppConstants.notificationChannelName,
      channelDescription: AppConstants.notificationChannelDesc,
      importance: Importance.max,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
      playSound: true,
      enableVibration: true,
    );
    const details = NotificationDetails(android: androidDetails);

    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduleTime,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: _encodeReminderPayload(id, title, body),
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduleTime,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: _encodeReminderPayload(id, title, body),
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  Future<void> cancelNotification(int id) async {
    await _plugin.cancel(id);
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  void _onNotificationTap(NotificationResponse response) async {
    final payload = response.payload;
    if (payload == null) return;
    if (payload.startsWith('{')) {
      final decoded = jsonDecode(payload);
      if (decoded is Map && decoded['type'] == 'reminder') {
        final prefs = await SharedPreferences.getInstance();
        final title = (decoded['title'] ?? '').toString().trim();
        final body = (decoded['body'] ?? '').toString().trim();
        final id = int.tryParse('${decoded['id'] ?? ''}');

        if (title.isNotEmpty || body.isNotEmpty) {
          await prefs.setString(AppConstants.pendingVoicePromptTitle, title);
          await prefs.setString(AppConstants.pendingVoicePromptBody, body);
        }

        if (id != null) {
          await prefs.remove('${AppConstants.pendingAckPrefix}$id');
        }
        return;
      }
    }
    if (payload.startsWith('digest:')) {
      final digestType = payload.split(':').last.trim();
      final isEvening = digestType == AppConstants.eveningDigestType;
      final prefs = await SharedPreferences.getInstance();
      final title = prefs.getString(
        isEvening
            ? AppConstants.eveningDigestTitle
            : AppConstants.morningDigestTitle,
      );
      final body = prefs.getString(
        isEvening
            ? AppConstants.eveningDigestBody
            : AppConstants.morningDigestBody,
      );

      if ((title ?? '').trim().isNotEmpty || (body ?? '').trim().isNotEmpty) {
        await prefs.setString(
          AppConstants.pendingVoicePromptTitle,
          (title ?? '').trim(),
        );
        await prefs.setString(
          AppConstants.pendingVoicePromptBody,
          (body ?? '').trim(),
        );
      }
      return;
    }

    final alarmId = int.tryParse(payload);
    if (alarmId == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('${AppConstants.pendingAckPrefix}$alarmId');
    // Mark completed logic is handled in the DAO from the main app context
  }

  Future<void> requestPermission() async {
    await init();
    if (Platform.isAndroid) {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();
      try {
        await androidPlugin?.requestExactAlarmsPermission();
      } catch (_) {
        // Some Android versions or vendors do not expose exact alarm request UI.
      }
    }
  }

  String _encodeReminderPayload(int id, String title, String body) {
    return jsonEncode({
      'type': 'reminder',
      'id': id,
      'title': title,
      'body': body,
    });
  }
}
