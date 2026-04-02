import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/database/app_database.dart';
import '../../../core/services/alarm_service.dart';
import '../../../core/services/daily_digest_service.dart';
import '../../../core/services/notification_service.dart';
import '../../dashboard/provider/dashboard_provider.dart';
import '../data/reminder_dao.dart';
import '../services/backend_tasks_service.dart';
import '../services/foreground_reminder_coordinator.dart';
import '../services/reminder_backend_sync_service.dart';
import '../services/reminder_lifecycle_service.dart';
import '../services/reminder_task_link_store.dart';

part 'reminders_provider.g.dart';

// --- Database Provider ---
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

// --- DAO Provider ---
final reminderDaoProvider = Provider<ReminderDao>((ref) {
  return ReminderDao(ref.watch(databaseProvider));
});

// --- Alarm Service Provider ---
final alarmServiceProvider = Provider<AlarmService>((ref) {
  return AlarmService();
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final reminderTaskLinkStoreProvider = Provider<ReminderTaskLinkStore>((ref) {
  return ReminderTaskLinkStore();
});

final backendTasksServiceProvider = Provider<BackendTasksService>((ref) {
  return BackendTasksService();
});

final reminderLifecycleServiceProvider = Provider<ReminderLifecycleService>((
  ref,
) {
  return ReminderLifecycleService(
    reminderDao: ref.watch(reminderDaoProvider),
    alarmService: ref.watch(alarmServiceProvider),
    notificationService: ref.watch(notificationServiceProvider),
    backendTasksService: ref.watch(backendTasksServiceProvider),
    linkStore: ref.watch(reminderTaskLinkStoreProvider),
  );
});

final reminderBackendSyncServiceProvider = Provider<ReminderBackendSyncService>(
  (ref) {
    return ReminderBackendSyncService(
      reminderDao: ref.watch(reminderDaoProvider),
      alarmService: ref.watch(alarmServiceProvider),
      notificationService: ref.watch(notificationServiceProvider),
      backendTasksService: ref.watch(backendTasksServiceProvider),
      linkStore: ref.watch(reminderTaskLinkStoreProvider),
    );
  },
);

final foregroundReminderCoordinatorProvider =
    Provider<ForegroundReminderCoordinator>((ref) {
  final coordinator = ForegroundReminderCoordinator(
    notificationService: ref.watch(notificationServiceProvider),
  );
  ref.onDispose(coordinator.dispose);
  return coordinator;
});

// --- Reminders Stream Provider ---
final remindersStreamProvider = StreamProvider<List<Reminder>>((ref) {
  Future.microtask(() async {
    try {
      await ref.read(reminderBackendSyncServiceProvider).syncFromBackend();
    } catch (_) {}
  });
  return ref.watch(reminderDaoProvider).watchAll();
});

// --- Reminders Notifier ---
@riverpod
class RemindersNotifier extends _$RemindersNotifier {
  @override
  Future<List<Reminder>> build() async {
    // Subscribe to the stream and rebuild when data changes
    final stream = ref.watch(remindersStreamProvider);
    return stream.when(
      data: (data) => data,
      loading: () => [],
      error: (e, _) => throw e,
    );
  }

  Future<void> addReminder({
    required String title,
    required String category,
    required DateTime scheduledAt,
    bool isRepeating = false,
    String? repeatType,
  }) async {
    final lifecycle = ref.read(reminderLifecycleServiceProvider);
    final alarmId = DateTime.now().millisecondsSinceEpoch % 2147483647;

    final companion = RemindersCompanion.insert(
      title: title,
      category: category,
      scheduledAt: scheduledAt,
      isRepeating: Value(isRepeating),
      repeatType: Value(repeatType),
      alarmId: alarmId,
    );

    try {
      await lifecycle.createReminder(companion);
      ref.invalidate(dashboardSummaryProvider);
      unawaited(
        ref.read(dailyDigestServiceProvider).refreshAndScheduleDigests(),
      );
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> deleteReminder(Reminder reminder) async {
    final lifecycle = ref.read(reminderLifecycleServiceProvider);
    try {
      await lifecycle.deleteReminder(reminder);
      ref.invalidate(dashboardSummaryProvider);
      unawaited(
        ref.read(dailyDigestServiceProvider).refreshAndScheduleDigests(),
      );
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> markCompleted(Reminder reminder) async {
    final lifecycle = ref.read(reminderLifecycleServiceProvider);
    try {
      await lifecycle.markCompleted(reminder);
      ref.invalidate(dashboardSummaryProvider);
      unawaited(
        ref.read(dailyDigestServiceProvider).refreshAndScheduleDigests(),
      );
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}
