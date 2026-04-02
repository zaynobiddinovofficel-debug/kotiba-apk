import '../../../core/database/app_database.dart';
import '../../../core/services/alarm_service.dart';
import '../../../core/services/notification_service.dart';
import '../data/reminder_dao.dart';
import 'backend_task_mapper.dart';
import 'backend_tasks_service.dart';
import 'reminder_task_link_store.dart';

class ReminderLifecycleService {
  ReminderLifecycleService({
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

  Future<int> createReminder(RemindersCompanion companion) async {
    final payload = BackendTaskMapper.createPayloadFromReminder(
      title: companion.title.value,
      scheduledAt: companion.scheduledAt.value,
      isRepeating: companion.isRepeating.value,
      repeatType: companion.repeatType.value,
      category: companion.category.value,
    );

    final createdTask = await _backendTasksService.createTask(payload);
    final backendTaskId = BackendTaskMapper.taskId(createdTask);
    final reminderId = await _reminderDao.insert(companion);
    if (backendTaskId != null) {
      await _linkStore.saveLink(
        backendTaskId: backendTaskId,
        reminderId: reminderId,
      );
    }
    final scheduledAt = companion.scheduledAt.value;

    if (scheduledAt.isAfter(DateTime.now())) {
      await _alarmService.scheduleAlarm(
        alarmId: companion.alarmId.value,
        scheduledAt: scheduledAt,
        title: companion.title.value,
      );
      await _notificationService.scheduleReminder(
        id: companion.alarmId.value,
        title: companion.title.value,
        scheduledAt: scheduledAt,
      );
    }

    return reminderId;
  }

  Future<void> deleteReminder(Reminder reminder) async {
    final backendTaskId = await _linkStore.getBackendTaskId(reminder.id);
    if (backendTaskId != null) {
      await _backendTasksService.deleteTask(backendTaskId);
      await _linkStore.removeByBackendTaskId(backendTaskId);
    }
    await _reminderDao.delete(reminder.id);
    await _alarmService.cancelAlarm(reminder.alarmId);
    await _notificationService.cancelNotification(reminder.alarmId);
  }

  Future<void> markCompleted(Reminder reminder) async {
    final backendTaskId = await _linkStore.getBackendTaskId(reminder.id);
    if (backendTaskId != null) {
      await _backendTasksService.updateTask(
        backendTaskId,
        {'isCompleted': true},
      );
    }
    await _reminderDao.markCompleted(reminder.id);
    await _alarmService.cancelAlarm(reminder.alarmId);
    await _notificationService.cancelNotification(reminder.alarmId);
  }
}
