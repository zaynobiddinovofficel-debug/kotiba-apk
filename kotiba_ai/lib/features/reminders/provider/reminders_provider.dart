import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/database/app_database.dart';
import '../../../core/services/alarm_service.dart';
import '../data/reminder_dao.dart';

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

// --- Reminders Stream Provider ---
final remindersStreamProvider = StreamProvider<List<Reminder>>((ref) {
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
    final dao = ref.read(reminderDaoProvider);
    final alarmService = ref.read(alarmServiceProvider);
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
      await dao.insert(companion);
      if (scheduledAt.isAfter(DateTime.now())) {
        await alarmService.scheduleAlarm(
          alarmId: alarmId,
          scheduledAt: scheduledAt,
          title: title,
        );
      }
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> deleteReminder(Reminder reminder) async {
    final dao = ref.read(reminderDaoProvider);
    final alarmService = ref.read(alarmServiceProvider);
    try {
      await dao.delete(reminder.id);
      await alarmService.cancelAlarm(reminder.alarmId);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> markCompleted(Reminder reminder) async {
    final dao = ref.read(reminderDaoProvider);
    final alarmService = ref.read(alarmServiceProvider);
    try {
      await dao.markCompleted(reminder.id);
      await alarmService.cancelAlarm(reminder.alarmId);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}
