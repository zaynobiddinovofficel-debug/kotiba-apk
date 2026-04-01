import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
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
    await AndroidAlarmManager.oneShotAt(
      scheduledAt,
      alarmId,
      alarmCallback,
      exact: true,
      wakeup: true,
      alarmClock: true,
      rescheduleOnReboot: true,
      params: {'alarmId': alarmId, 'title': title},
    );
  }

  Future<void> cancelAlarm(int alarmId) async {
    await AndroidAlarmManager.cancel(alarmId);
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
    if (connectivity != ConnectivityResult.none) {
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
