import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_payload_reader.dart';
import '../../../core/services/ai_service.dart';
import '../../reminders/services/backend_task_mapper.dart';

class AssistantCommandResult {
  const AssistantCommandResult({
    required this.intent,
    required this.assistantReply,
    required this.raw,
    this.suggestion,
  });

  final String intent;
  final String assistantReply;
  final Map<String, dynamic> raw;
  final AiSuggestion? suggestion;
}

class AssistantCommandService {
  AssistantCommandService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<AssistantCommandResult> processText(String text) async {
    final response = await _apiClient.raw.post(
      '/assistant/respond',
      data: {'text': text},
    );

    final payload = ApiPayloadReader.pickMap(
      response.data,
      keys: const ['data', 'result'],
    );

    return fromPayload(payload, fallbackText: text);
  }

  AssistantCommandResult fromPayload(
    Map<String, dynamic> payload, {
    String fallbackText = '',
  }) {
    final userText = (payload['userText'] ?? fallbackText).toString().trim();

    final intent = (payload['intent'] ?? '').toString().trim();
    final assistantReply = (payload['aiText'] ?? '').toString().trim();

    final createdTasks = _extractList(payload['createdTasks']);
    final plannedTasks = _extractList(payload['tasks']);
    final createdExpenses = _extractList(payload['createdExpenses']);
    final plannedExpenses = _extractList(payload['expenses']);
    final createdNotes = _extractList(payload['createdNotes']);
    final plannedNotes = _extractList(payload['notes']);

    AiSuggestion? suggestion;
    if (createdTasks.isNotEmpty) {
      suggestion = _mapTaskToSuggestion(
        task: createdTasks.first,
        transcript: userText,
        intent: intent,
        assistantReply: assistantReply,
        persistedRemotely: true,
      );
    } else if (createdExpenses.isNotEmpty) {
      suggestion = _mapExpenseToSuggestion(
        expense: createdExpenses.first,
        transcript: userText,
        intent: intent,
        assistantReply: assistantReply,
        persistedRemotely: true,
      );
    } else if (createdNotes.isNotEmpty) {
      suggestion = _mapNoteToSuggestion(
        note: createdNotes.first,
        transcript: userText,
        intent: intent,
        assistantReply: assistantReply,
        persistedRemotely: true,
      );
    } else if (plannedTasks.isNotEmpty) {
      suggestion = _mapPlannedTaskToSuggestion(
        task: plannedTasks.first,
        transcript: userText,
        intent: intent,
        assistantReply: assistantReply,
      );
    } else if (plannedExpenses.isNotEmpty) {
      suggestion = _mapPlannedExpenseToSuggestion(
        expense: plannedExpenses.first,
        transcript: userText,
        intent: intent,
        assistantReply: assistantReply,
      );
    } else if (plannedNotes.isNotEmpty) {
      suggestion = _mapPlannedNoteToSuggestion(
        note: plannedNotes.first,
        transcript: userText,
        intent: intent,
        assistantReply: assistantReply,
      );
    }

    return AssistantCommandResult(
      intent: intent,
      assistantReply: assistantReply,
      raw: payload,
      suggestion: suggestion,
    );
  }

  AiSuggestion _mapExpenseToSuggestion({
    required Map<String, dynamic> expense,
    required String transcript,
    required String intent,
    required String assistantReply,
    required bool persistedRemotely,
  }) {
    return AiSuggestion(
      title: (expense['title'] ?? 'Xarajat').toString().trim(),
      category: AppConstants.categoryPersonal,
      suggestedHour: DateTime.now().hour,
      suggestedMinute: DateTime.now().minute,
      suggestedDayOffset: 0,
      note:
          '${(expense['amount'] ?? '').toString().trim()} ${(expense['currency'] ?? 'UZS').toString().trim()}',
      normalizedText: transcript,
      source: 'backend-expense',
      confidence: 1,
      intent: intent,
      assistantReply: assistantReply,
      entityType: 'expense',
      persistedRemotely: persistedRemotely,
    );
  }

  AiSuggestion _mapPlannedExpenseToSuggestion({
    required Map<String, dynamic> expense,
    required String transcript,
    required String intent,
    required String assistantReply,
  }) {
    return AiSuggestion(
      title: (expense['title'] ?? 'Xarajat').toString().trim(),
      category: AppConstants.categoryPersonal,
      suggestedHour: DateTime.now().hour,
      suggestedMinute: DateTime.now().minute,
      suggestedDayOffset: 0,
      note:
          '${(expense['amount'] ?? '').toString().trim()} ${(expense['currency'] ?? 'UZS').toString().trim()}',
      normalizedText: transcript,
      source: 'backend-expense-preview',
      confidence: 0.95,
      intent: intent,
      assistantReply: assistantReply,
      entityType: 'expense',
      persistedRemotely: false,
    );
  }

  AiSuggestion _mapNoteToSuggestion({
    required Map<String, dynamic> note,
    required String transcript,
    required String intent,
    required String assistantReply,
    required bool persistedRemotely,
  }) {
    return AiSuggestion(
      title: (note['title'] ?? 'Kundalik').toString().trim(),
      category: AppConstants.categoryPersonal,
      suggestedHour: DateTime.now().hour,
      suggestedMinute: DateTime.now().minute,
      suggestedDayOffset: 0,
      note: (note['body'] ?? '').toString().trim(),
      noteBody: (note['body'] ?? '').toString().trim(),
      normalizedText: transcript,
      source: 'backend-note',
      confidence: 1,
      backendNoteId: (note['_id'] ?? note['id'] ?? '').toString().trim(),
      intent: intent,
      assistantReply: assistantReply,
      entityType: 'note',
      persistedRemotely: persistedRemotely,
    );
  }

  AiSuggestion _mapPlannedNoteToSuggestion({
    required Map<String, dynamic> note,
    required String transcript,
    required String intent,
    required String assistantReply,
  }) {
    return AiSuggestion(
      title: (note['title'] ?? 'Kundalik').toString().trim(),
      category: AppConstants.categoryPersonal,
      suggestedHour: DateTime.now().hour,
      suggestedMinute: DateTime.now().minute,
      suggestedDayOffset: 0,
      note: (note['body'] ?? '').toString().trim(),
      noteBody: (note['body'] ?? '').toString().trim(),
      normalizedText: transcript,
      source: 'backend-note-preview',
      confidence: 0.95,
      intent: intent,
      assistantReply: assistantReply,
      entityType: 'note',
      persistedRemotely: false,
    );
  }

  AiSuggestion _mapTaskToSuggestion({
    required Map<String, dynamic> task,
    required String transcript,
    required String intent,
    required String assistantReply,
    required bool persistedRemotely,
  }) {
    final scheduledAt = BackendTaskMapper.scheduledAt(task) ?? DateTime.now();
    final now = DateTime.now();
    final dayOffset = DateTime(
      scheduledAt.year,
      scheduledAt.month,
      scheduledAt.day,
    )
        .difference(
          DateTime(now.year, now.month, now.day),
        )
        .inDays;

    return AiSuggestion(
      title: BackendTaskMapper.title(task),
      category: BackendTaskMapper.category(task),
      suggestedHour: scheduledAt.hour,
      suggestedMinute: scheduledAt.minute,
      suggestedDayOffset: dayOffset,
      note: (task['note'] ?? '').toString().trim().isEmpty
          ? null
          : (task['note']).toString().trim(),
      remindBeforeMinutes: _asInt(task['remindBeforeMinutes']),
      isRepeating: BackendTaskMapper.isRepeating(task),
      repeatType: BackendTaskMapper.repeatType(task),
      normalizedText: transcript,
      source: 'backend',
      confidence: 1,
      backendTaskId: BackendTaskMapper.taskId(task),
      intent: intent,
      assistantReply: assistantReply,
      persistedRemotely: persistedRemotely,
    );
  }

  AiSuggestion _mapPlannedTaskToSuggestion({
    required Map<String, dynamic> task,
    required String transcript,
    required String intent,
    required String assistantReply,
  }) {
    final rawSchedule = (task['schedule_at'] ?? '').toString().trim();
    DateTime? scheduledAt;
    if (rawSchedule.isNotEmpty) {
      try {
        scheduledAt = DateTime.parse(rawSchedule).toLocal();
      } catch (_) {}
    }

    final plannedAt = scheduledAt ??
        DateTime(
          DateTime.now().year,
          DateTime.now().month,
          DateTime.now().day,
          AppConstants.defaultReminderHour,
          AppConstants.defaultReminderMinute,
        );
    final now = DateTime.now();
    final dayOffset = DateTime(
      plannedAt.year,
      plannedAt.month,
      plannedAt.day,
    )
        .difference(
          DateTime(now.year, now.month, now.day),
        )
        .inDays;
    final repeat = _extractRepeat(task['repeat']);

    return AiSuggestion(
      title: (task['title'] ?? 'Eslatma').toString().trim(),
      category: AppConstants.categoryPersonal,
      suggestedHour: plannedAt.hour,
      suggestedMinute: plannedAt.minute,
      suggestedDayOffset: dayOffset,
      note: (task['note'] ?? '').toString().trim().isEmpty
          ? null
          : (task['note']).toString().trim(),
      remindBeforeMinutes: _asInt(task['remind_before_minutes']),
      isRepeating: repeat.$1,
      repeatType: repeat.$2,
      normalizedText: transcript,
      source: 'backend-preview',
      confidence: 0.95,
      intent: intent,
      assistantReply: assistantReply,
      persistedRemotely: false,
    );
  }

  List<Map<String, dynamic>> _extractList(dynamic raw) {
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    return const [];
  }

  (bool, String?) _extractRepeat(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      final type = (raw['type'] ?? '').toString().trim();
      return (type.isNotEmpty && type != AppConstants.repeatNone, type);
    }
    if (raw is Map) {
      final type = (raw['type'] ?? '').toString().trim();
      return (type.isNotEmpty && type != AppConstants.repeatNone, type);
    }
    return (false, null);
  }

  int _asInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is double) {
      return value.round();
    }
    return int.tryParse('${value ?? ''}') ?? 0;
  }
}
