import '../../../core/services/alarm_service.dart';
import '../../../core/services/notification_service.dart';
import '../data/reminder_dao.dart';
import '../data/reminder_model.dart';
import 'backend_task_mapper.dart';
import 'backend_tasks_service.dart';
import 'reminder_task_link_store.dart';

class ReminderBackendSyncService {
  ReminderBackendSyncService({
    required ReminderDao reminderDao,
    required AlarmService alarmService,
    required NotificationService notificationService,
    BackendTasksService? backendTasksService,
    ReminderTaskLinkStore? linkStore,
  })  : _reminderDao = reminderDao,
        _alarmService = alarmService,
        _notificationService = notificationService,
        _backendTasksService = backendTasksService ?? BackendTasksService(),
        _linkStore = linkStore ?? ReminderTaskLinkStore();

  final ReminderDao _reminderDao;
  final AlarmService _alarmService;
  final NotificationService _notificationService;
  final BackendTasksService _backendTasksService;
  final ReminderTaskLinkStore _linkStore;

  Future<void> syncFromBackend() async {
    final remoteTasks = await _backendTasksService.getTasks();
    final localReminders = await _reminderDao.getAll();
    final localById = {
      for (final reminder in localReminders) reminder.id: reminder,
    };
    final links = await _linkStore.readLinks();
    final remoteIds = <String>{};

    for (final task in remoteTasks) {
      final backendTaskId = BackendTaskMapper.taskId(task);
      final scheduledAt = BackendTaskMapper.scheduledAt(task);
      if (backendTaskId == null || scheduledAt == null) {
        continue;
      }

      remoteIds.add(backendTaskId);
      final existingReminderId = links[backendTaskId];
      final existingReminder = existingReminderId == null
          ? null
          : localById[existingReminderId];

      if (existingReminder != null) {
        final updatedReminder = BackendTaskMapper.mapToReminder(
          existing: existingReminder,
          task: task,
          reminderId: existingReminder.id,
        );
        await _reminderDao.update(updatedReminder);
        await _syncAlarm(updatedReminder);
        continue;
      }

      final insertedId = await _reminderDao.insert(
        BackendTaskMapper.companionFromTask(task),
      );
      await _linkStore.saveLink(
        backendTaskId: backendTaskId,
        reminderId: insertedId,
      );

      final insertedReminder = (await _reminderDao.getById(insertedId));
      if (insertedReminder != null) {
        await _syncAlarm(insertedReminder);
      }
    }

    for (final entry in links.entries) {
      if (remoteIds.contains(entry.key)) {
        continue;
      }

      final reminder = localById[entry.value];
      if (reminder != null) {
        await _alarmService.cancelAlarm(reminder.alarmId);
        await _notificationService.cancelNotification(reminder.alarmId);
        await _reminderDao.delete(reminder.id);
      }
      await _linkStore.removeByBackendTaskId(entry.key);
    }
  }

  Future<void> _syncAlarm(Reminder reminder) async {
    await _alarmService.cancelAlarm(reminder.alarmId);
    if (!reminder.isCompleted && reminder.scheduledAt.isAfter(DateTime.now())) {
      await _alarmService.scheduleAlarm(
        alarmId: reminder.alarmId,
        scheduledAt: reminder.scheduledAt,
        title: reminder.title,
      );
      await _notificationService.scheduleReminder(
        id: reminder.alarmId,
        title: reminder.title,
        scheduledAt: reminder.scheduledAt,
      );
    }
  }
}
