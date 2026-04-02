import 'dart:ui';

import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import 'notification_service.dart';
import 'tts_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class AlarmService {
  static final AlarmService _instance = AlarmService._internal();
  factory AlarmService() => _instance;
  AlarmService._internal();

  Future<void> init() async {
    await AndroidAlarmManager.initialize();
  }

  Future<void> scheduleAlarm({
    required int alarmId,
    required DateTime scheduledAt,
    required String title,
  }) async {
    await _scheduleOneShot(
      scheduledAt: scheduledAt,
      alarmId: alarmId,
      params: {'alarmId': alarmId, 'title': title, 'type': 'reminder'},
    );
  }

  Future<void> scheduleDigestAlarm({
    required int alarmId,
    required DateTime scheduledAt,
    required String digestType,
  }) async {
    await _scheduleOneShot(
      scheduledAt: scheduledAt,
      alarmId: alarmId,
      params: {'alarmId': alarmId, 'type': 'digest', 'digestType': digestType},
    );
  }

  Future<void> cancelAlarm(int alarmId) async {
    await AndroidAlarmManager.cancel(alarmId);
  }

  Future<void> _scheduleOneShot({
    required DateTime scheduledAt,
    required int alarmId,
    required Map<String, dynamic> params,
  }) async {
    try {
      await AndroidAlarmManager.oneShotAt(
        scheduledAt,
        alarmId,
        alarmCallback,
        exact: true,
        wakeup: true,
        alarmClock: true,
        rescheduleOnReboot: true,
        params: params,
      );
    } catch (_) {
      await AndroidAlarmManager.oneShotAt(
        scheduledAt,
        alarmId,
        alarmCallback,
        exact: false,
        wakeup: true,
        alarmClock: false,
        rescheduleOnReboot: true,
        params: params,
      );
    }
  }

  /// Called from BOOT_COMPLETED via BootReceiver to restore alarms
  Future<void> restoreAlarms(List<Map<String, dynamic>> pendingAlarms) async {
    for (final alarm in pendingAlarms) {
      final scheduledAt = alarm['scheduledAt'] as DateTime;
      if (scheduledAt.isAfter(DateTime.now())) {
        await scheduleAlarm(
          alarmId: alarm['alarmId'] as int,
          scheduledAt: scheduledAt,
          title: alarm['title'] as String,
        );
      }
    }
  }
}

/// Top-level callback executed in background isolate by AlarmManager
@pragma('vm:entry-point')
Future<void> alarmCallback(int id, Map<String, dynamic>? params) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();

  final type = params?['type'] as String? ?? 'reminder';
  if (type == 'digest') {
    await _handleDigestAlarm(id, params);
    return;
  }

  await _handleReminderAlarm(id, params);
}

Future<void> _handleReminderAlarm(int id, Map<String, dynamic>? params) async {
  final alarmId = params?['alarmId'] as int? ?? id;
  final title = params?['title'] as String? ?? 'Eslatma';

  final notificationService = NotificationService();
  await notificationService.init();

  // Show notification
  await notificationService.showReminder(
    id: alarmId,
    title: title,
    body: 'Vaqti keldi!',
  );

  // Mark pending ACK
  final prefs = await SharedPreferences.getInstance();
  final pendingKey = '${AppConstants.pendingAckPrefix}$alarmId';
  await prefs.setBool(pendingKey, true);

  // Try TTS if internet available
  try {
    final connectivity = await Connectivity().checkConnectivity();
    if (!connectivity.contains(ConnectivityResult.none)) {
      final ttsService = TtsService();
      await ttsService.speak(title);
    }
  } catch (_) {}

  // Wait 120 seconds, then check if still pending
  await Future.delayed(const Duration(seconds: AppConstants.ackTimeoutSeconds));

  final stillPending = prefs.getBool(pendingKey) ?? false;
  if (stillPending) {
    // Repeat notification
    await notificationService.showReminder(
      id: alarmId + 10000,
      title: title,
      body: 'Eslatma qaytarilmoqda!',
    );
    await prefs.remove(pendingKey);
  }
}

Future<void> _handleDigestAlarm(int id, Map<String, dynamic>? params) async {
  final alarmId = params?['alarmId'] as int? ?? id;
  final digestType =
      params?['digestType'] as String? ?? AppConstants.morningDigestType;

  final notificationService = NotificationService();
  await notificationService.init();

  final prefs = await SharedPreferences.getInstance();
  final isEvening = digestType == AppConstants.eveningDigestType;
  final title = prefs.getString(
        isEvening
            ? AppConstants.eveningDigestTitle
            : AppConstants.morningDigestTitle,
      ) ??
      (isEvening ? 'Kechki maslahat' : 'Hayrli tong!');
  final body = prefs.getString(
        isEvening
            ? AppConstants.eveningDigestBody
            : AppConstants.morningDigestBody,
      ) ??
      '';

  await notificationService.showReminder(
    id: alarmId,
    title: title,
    body: body,
    payload: 'digest:$digestType',
  );

  final hour = prefs.getInt(
        isEvening ? AppConstants.eveningSummaryHour : AppConstants.briefingHour,
      ) ??
      (isEvening
          ? AppConstants.defaultEveningSummaryHour
          : AppConstants.defaultBriefingHour);

  var nextRun = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
    hour,
  ).add(const Duration(days: 1));

  if (!nextRun.isAfter(DateTime.now())) {
    nextRun = nextRun.add(const Duration(days: 1));
  }

  try {
    await AndroidAlarmManager.oneShotAt(
      nextRun,
      alarmId,
      alarmCallback,
      exact: true,
      wakeup: true,
      alarmClock: true,
      rescheduleOnReboot: true,
      params: {'alarmId': alarmId, 'type': 'digest', 'digestType': digestType},
    );
  } catch (_) {
    await AndroidAlarmManager.oneShotAt(
      nextRun,
      alarmId,
      alarmCallback,
      exact: false,
      wakeup: true,
      alarmClock: false,
      rescheduleOnReboot: true,
      params: {'alarmId': alarmId, 'type': 'digest', 'digestType': digestType},
    );
  }
}
