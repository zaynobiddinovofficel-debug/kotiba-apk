import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';

class ReminderDao {
  final AppDatabase _db;
  ReminderDao(this._db);

  Stream<List<Reminder>> watchAll() {
    return (_db.select(_db.reminders)
          ..orderBy([(r) => OrderingTerm.asc(r.scheduledAt)]))
        .watch();
  }

  Future<List<Reminder>> getAll() {
    return (_db.select(_db.reminders)
          ..orderBy([(r) => OrderingTerm.asc(r.scheduledAt)]))
        .get();
  }

  Future<List<Reminder>> getPending() {
    return (_db.select(_db.reminders)
          ..where((r) =>
              r.isCompleted.equals(false) &
              r.scheduledAt.isBiggerOrEqualValue(DateTime.now()))
          ..orderBy([(r) => OrderingTerm.asc(r.scheduledAt)]))
        .get();
  }

  Future<int> insert(RemindersCompanion companion) {
    return _db.into(_db.reminders).insert(companion);
  }

  Future<bool> update(Reminder reminder) {
    return _db.update(_db.reminders).replace(reminder);
  }

  Future<int> delete(int id) {
    return (_db.delete(_db.reminders)..where((r) => r.id.equals(id))).go();
  }

  Future<void> markCompleted(int id) async {
    await (_db.update(_db.reminders)..where((r) => r.id.equals(id)))
        .write(const RemindersCompanion(isCompleted: Value(true)));
  }

  Future<Reminder?> getByAlarmId(int alarmId) async {
    final results = await (_db.select(_db.reminders)
          ..where((r) => r.alarmId.equals(alarmId)))
        .get();
    return results.isEmpty ? null : results.first;
  }

  Future<Reminder?> getById(int id) async {
    final results =
        await (_db.select(_db.reminders)..where((r) => r.id.equals(id))).get();
    return results.isEmpty ? null : results.first;
  }
}
