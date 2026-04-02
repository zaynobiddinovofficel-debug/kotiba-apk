import 'package:drift/drift.dart' show Value;

import '../../../core/constants/app_constants.dart';
import '../data/reminder_model.dart';

class BackendTaskMapper {
  const BackendTaskMapper._();

  static String? taskId(Map<String, dynamic> task) {
    final id = task['_id'] ?? task['id'];
    if (id == null) {
      return null;
    }
    final value = '$id'.trim();
    return value.isEmpty ? null : value;
  }

  static DateTime? scheduledAt(Map<String, dynamic> task) {
    final raw =
        task['reminderAt'] ?? task['scheduleAt'] ?? task['dueAt'] ?? task['createdAt'];
    if (raw is! String || raw.trim().isEmpty) {
      return null;
    }

    try {
      return DateTime.parse(raw).toLocal();
    } catch (_) {
      return null;
    }
  }

  static String title(Map<String, dynamic> task) {
    final value = (task['title'] ?? '').toString().trim();
    return value.isEmpty ? 'Eslatma' : value;
  }

  static String category(Map<String, dynamic> task) {
    final text = [
      task['title'],
      task['note'],
      task['description'],
      task['actionText'],
    ].map((value) => (value ?? '').toString().toLowerCase()).join(' ');

    const healthKeywords = [
      'dori',
      'suv',
      'salomat',
      'vrach',
      'doktor',
      'shifokor',
      'sport',
      'mashq',
      'namoz',
    ];

    const workKeywords = [
      'ish',
      'uchrashuv',
      'mijoz',
      'qo\'ng\'iroq',
      'call',
      'meeting',
      'crm',
      'hisobot',
      'topshiriq',
    ];

    if (healthKeywords.any(text.contains)) {
      return AppConstants.categoryHealth;
    }
    if (workKeywords.any(text.contains)) {
      return AppConstants.categoryWork;
    }
    return AppConstants.categoryPersonal;
  }

  static bool isRepeating(Map<String, dynamic> task) {
    final repeat = task['repeat'];
    if (repeat is Map<String, dynamic>) {
      return ((repeat['type'] ?? 'none').toString().toLowerCase()) !=
          AppConstants.repeatNone;
    }
    if (repeat is Map) {
      return ((repeat['type'] ?? 'none').toString().toLowerCase()) !=
          AppConstants.repeatNone;
    }
    return false;
  }

  static String? repeatType(Map<String, dynamic> task) {
    final repeat = task['repeat'];
    if (repeat is Map<String, dynamic>) {
      final type = (repeat['type'] ?? '').toString().trim();
      return type.isEmpty || type == AppConstants.repeatNone ? null : type;
    }
    if (repeat is Map) {
      final type = (repeat['type'] ?? '').toString().trim();
      return type.isEmpty || type == AppConstants.repeatNone ? null : type;
    }
    return null;
  }

  static int alarmIdForTaskId(String backendTaskId) {
    final hash = backendTaskId.hashCode & 0x7fffffff;
    return hash == 0 ? 1 : hash;
  }

  static Map<String, dynamic> createPayloadFromReminder({
    required String title,
    required DateTime scheduledAt,
    required bool isRepeating,
    String? repeatType,
    String category = AppConstants.categoryPersonal,
  }) {
    final safeRepeatType = repeatType?.trim().isNotEmpty == true
        ? repeatType!.trim()
        : AppConstants.repeatNone;
    final localTime = scheduledAt.toLocal();
    final iso = localTime.toUtc().toIso8601String();

    return {
      'title': title,
      'note': '',
      'description': '',
      'locationLabel': '',
      'actionText': '$title vaqti keldi',
      'scheduleAt': iso,
      'reminderAt': iso,
      'remindBeforeMinutes': 0,
      'repeat': {
        'type': isRepeating ? safeRepeatType : AppConstants.repeatNone,
        'intervalMinutes': null,
      },
      'notifyInSite': true,
      'notifyVoice': true,
      'reminderEnabled': true,
      'source': category == AppConstants.categoryWork ? 'assistant' : 'manual',
    };
  }

  static Reminder mapToReminder({
    required Reminder? existing,
    required Map<String, dynamic> task,
    required int reminderId,
  }) {
    final backendTaskId = taskId(task);
    final scheduled = scheduledAt(task) ?? DateTime.now();
    final alarmId = backendTaskId == null
        ? existing?.alarmId ?? DateTime.now().millisecondsSinceEpoch % 2147483647
        : alarmIdForTaskId(backendTaskId);

    return Reminder(
      id: reminderId,
      title: title(task),
      category: category(task),
      scheduledAt: scheduled,
      isCompleted: (task['isCompleted'] ?? false) == true,
      isRepeating: isRepeating(task),
      repeatType: repeatType(task),
      alarmId: alarmId,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );
  }

  static RemindersCompanion companionFromTask(Map<String, dynamic> task) {
    final backendTaskId = taskId(task);
    final scheduled = scheduledAt(task) ?? DateTime.now();
    return RemindersCompanion.insert(
      title: title(task),
      category: category(task),
      scheduledAt: scheduled,
      isRepeating: Value(isRepeating(task)),
      repeatType: Value(repeatType(task)),
      alarmId: backendTaskId == null
          ? DateTime.now().millisecondsSinceEpoch % 2147483647
          : alarmIdForTaskId(backendTaskId),
    );
  }
}
