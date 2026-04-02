import 'dart:async';

import '../../../core/services/notification_service.dart';
import '../../../core/services/tts_service.dart';
import '../data/reminder_model.dart';

class ForegroundReminderCoordinator {
  ForegroundReminderCoordinator({
    NotificationService? notificationService,
    TtsService? ttsService,
  })  : _notificationService = notificationService ?? NotificationService(),
        _ttsService = ttsService ?? TtsService();

  final NotificationService _notificationService;
  final TtsService _ttsService;
  final Map<int, Timer> _timers = {};
  final Map<int, DateTime> _targets = {};

  Future<void> sync(List<Reminder> reminders) async {
    final now = DateTime.now();
    final activeIds = reminders
        .where((reminder) => !reminder.isCompleted)
        .map((reminder) => reminder.alarmId)
        .toSet();

    final staleIds =
        _timers.keys.where((alarmId) => !activeIds.contains(alarmId)).toList();
    for (final alarmId in staleIds) {
      _cancel(alarmId);
    }

    for (final reminder in reminders) {
      if (reminder.isCompleted || !reminder.scheduledAt.isAfter(now)) {
        _cancel(reminder.alarmId);
        continue;
      }

      final existingTarget = _targets[reminder.alarmId];
      if (existingTarget != null &&
          existingTarget.isAtSameMomentAs(reminder.scheduledAt)) {
        continue;
      }

      _cancel(reminder.alarmId);
      _targets[reminder.alarmId] = reminder.scheduledAt;

      final delay = reminder.scheduledAt.difference(now);
      _timers[reminder.alarmId] = Timer(delay, () async {
        try {
          await _notificationService.showReminder(
            id: reminder.alarmId,
            title: reminder.title,
            body: 'Vaqti keldi!',
          );
          await _ttsService.speak('${reminder.title}. Vaqti keldi.');
        } catch (_) {
          // Foreground fallback must stay silent on failure.
        } finally {
          _cancel(reminder.alarmId);
        }
      });
    }
  }

  void dispose() {
    for (final alarmId in _timers.keys.toList()) {
      _cancel(alarmId);
    }
    unawaited(_ttsService.dispose());
  }

  void _cancel(int alarmId) {
    _timers.remove(alarmId)?.cancel();
    _targets.remove(alarmId);
  }
}
