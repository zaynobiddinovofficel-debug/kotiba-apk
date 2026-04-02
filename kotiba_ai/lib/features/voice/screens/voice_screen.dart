import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/ai_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../journal/provider/journal_provider.dart';
import '../../reminders/provider/reminders_provider.dart';
import '../provider/voice_provider.dart';

class VoiceScreen extends ConsumerStatefulWidget {
  const VoiceScreen({super.key});

  @override
  ConsumerState<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends ConsumerState<VoiceScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  TimeOfDay _selectedTime = TimeOfDay.now();
  DateTime _selectedDate = DateTime.now();
  bool _timeWasSetByAi = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (time == null) return;
    setState(() {
      _selectedDate = date;
      _selectedTime = time;
    });
  }

  Future<void> _save(BuildContext context) async {
    final voiceState = ref.read(voiceNotifierProvider);
    if (voiceState.suggestion == null && voiceState.transcript.isEmpty) return;

    final suggestion = voiceState.suggestion;
    final isNoteSuggestion =
        suggestion?.entityType == 'note' || suggestion?.intent == 'note';
    final title = (suggestion?.title.isNotEmpty == true)
        ? suggestion!.title
        : voiceState.transcript;

    if (isNoteSuggestion) {
      if (suggestion?.persistedRemotely == true &&
          (suggestion?.backendNoteId?.isNotEmpty ?? false)) {
        await refreshJournal(ref);
      } else {
        final noteBody = (suggestion?.noteBody?.isNotEmpty ?? false)
            ? suggestion!.noteBody!
            : voiceState.transcript;

        await ref.read(notesServiceProvider).createNote({
          'title': title.isEmpty ? 'Kundalik' : title,
          'body': noteBody,
        });
        await refreshJournal(ref);
      }

      ref.read(voiceNotifierProvider.notifier).reset();
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kundalik saqlandi!')),
      );
      return;
    }

    final category = suggestion?.category ?? AppConstants.categoryPersonal;
    final scheduledAt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    if (suggestion?.persistedRemotely == true &&
        (suggestion?.backendTaskId?.isNotEmpty ?? false)) {
      final taskId = suggestion!.backendTaskId!;
      final desiredUtc = scheduledAt.toUtc().toIso8601String();
      final originalScheduledAt = _suggestedDateTime(suggestion);
      final scheduleChanged = originalScheduledAt.year != scheduledAt.year ||
          originalScheduledAt.month != scheduledAt.month ||
          originalScheduledAt.day != scheduledAt.day ||
          originalScheduledAt.hour != scheduledAt.hour ||
          originalScheduledAt.minute != scheduledAt.minute;

      if (scheduleChanged) {
        await ref.read(backendTasksServiceProvider).updateTask(
          taskId,
          {
            'scheduleAt': desiredUtc,
            'dueAt': desiredUtc,
            'reminderAt': desiredUtc,
          },
        );
      }

      await ref.read(reminderBackendSyncServiceProvider).syncFromBackend();
    } else {
      await ref.read(remindersNotifierProvider.notifier).addReminder(
            title: title,
            category: category,
            scheduledAt: scheduledAt,
            isRepeating: suggestion?.isRepeating ?? false,
            repeatType: suggestion?.repeatType,
          );
    }

    ref.read(voiceNotifierProvider.notifier).reset();
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Eslatma saqlandi!')),
    );
  }

  DateTime _suggestedDateTime(AiSuggestion suggestion) {
    final baseDate = DateTime.now().add(
      Duration(days: suggestion.suggestedDayOffset),
    );
    return DateTime(
      baseDate.year,
      baseDate.month,
      baseDate.day,
      suggestion.suggestedHour,
      suggestion.suggestedMinute,
    );
  }

  @override
  Widget build(BuildContext context) {
    final voiceState = ref.watch(voiceNotifierProvider);
    final isRecording = voiceState.status == VoiceStatus.recording;
    final isProcessing = voiceState.status == VoiceStatus.processing;
    final isDone = voiceState.status == VoiceStatus.done;
    final isError = voiceState.status == VoiceStatus.error;
    final hasContent = isDone || voiceState.transcript.isNotEmpty;
    final isNoteSuggestion = voiceState.suggestion?.entityType == 'note' ||
        voiceState.suggestion?.intent == 'note';
    final statusTitle = _statusTitle(
      isRecording: isRecording,
      isProcessing: isProcessing,
      isDone: isDone,
      isError: isError,
      isNoteSuggestion: isNoteSuggestion,
    );
    final statusBody = _statusBody(
      isRecording: isRecording,
      isProcessing: isProcessing,
      isDone: isDone,
      isError: isError,
      isNoteSuggestion: isNoteSuggestion,
      suggestion: voiceState.suggestion,
    );

    if (isDone &&
        voiceState.suggestion != null &&
        !isNoteSuggestion &&
        !_timeWasSetByAi) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          final baseDate = DateTime.now().add(
            Duration(days: voiceState.suggestion!.suggestedDayOffset),
          );
          setState(() {
            _selectedDate = DateTime(
              baseDate.year,
              baseDate.month,
              baseDate.day,
            );
            _selectedTime = TimeOfDay(
              hour: voiceState.suggestion!.suggestedHour,
              minute: voiceState.suggestion!.suggestedMinute,
            );
            _timeWasSetByAi = true;
          });
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kotiba'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () {
            ref.read(voiceNotifierProvider.notifier).cancelRecording();
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            GestureDetector(
              onTap: isProcessing
                  ? null
                  : isRecording
                      ? () => ref
                          .read(voiceNotifierProvider.notifier)
                          .stopAndProcess()
                      : () => ref
                          .read(voiceNotifierProvider.notifier)
                          .startRecording(),
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  final scale =
                      isRecording ? 1.0 + 0.12 * _pulseController.value : 1.0;
                  final rippleOpacity =
                      isRecording ? 0.3 * _pulseController.value : 0.0;

                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color:
                              AppColors.warmPrimary.withOpacity(rippleOpacity),
                        ),
                      ),
                      Transform.scale(
                        scale: scale,
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isRecording
                                ? AppColors.warmPrimaryDark
                                : AppColors.warmPrimary,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.warmPrimary.withOpacity(0.4),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              )
                            ],
                          ),
                          child: isProcessing
                              ? const Padding(
                                  padding: EdgeInsets.all(28),
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 3,
                                  ),
                                )
                              : Icon(
                                  isRecording
                                      ? Icons.stop_rounded
                                      : Icons.mic_rounded,
                                  color: Colors.white,
                                  size: 44,
                                ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            Text(
              statusTitle,
              style: TextStyle(
                color: isError ? Colors.red : AppColors.warmText,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            if (isError && voiceState.error != null) ...[
              const SizedBox(height: 8),
              Text(
                voiceState.error!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 24),
            _VoicePresenceCard(
              isRecording: isRecording,
              isProcessing: isProcessing,
              isDone: isDone,
              isError: isError,
              body: statusBody,
            ),
            const SizedBox(height: 16),
            if (voiceState.suggestion != null)
              _SuggestionSummaryCard(
                suggestion: voiceState.suggestion!,
                isNoteSuggestion: isNoteSuggestion,
                categoryLabelBuilder: _categoryLabel,
              ),
            const Spacer(),
            if (hasContent && !isProcessing && !isNoteSuggestion)
              OutlinedButton.icon(
                onPressed: () => _pickDateTime(context),
                icon: const Icon(Icons.calendar_today_rounded, size: 16),
                label: Text(
                  '${_selectedDate.day}.${_selectedDate.month}.${_selectedDate.year}'
                  '  ${_selectedTime.hour.toString().padLeft(2, '0')}:'
                  '${_selectedTime.minute.toString().padLeft(2, '0')}',
                ),
              ),
            const SizedBox(height: 16),
            if (hasContent && !isProcessing)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        ref.read(voiceNotifierProvider.notifier).reset();
                        Navigator.of(context).pop();
                      },
                      child: const Text('Bekor qilish'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _save(context),
                      child: const Text('Saqlash'),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  String _categoryLabel(String category) {
    switch (category) {
      case AppConstants.categoryWork:
        return 'Ish';
      case AppConstants.categoryHealth:
        return 'Salomatlik';
      case AppConstants.categoryPersonal:
        return 'Shaxsiy';
      default:
        return category;
    }
  }

  String _statusTitle({
    required bool isRecording,
    required bool isProcessing,
    required bool isDone,
    required bool isError,
    required bool isNoteSuggestion,
  }) {
    if (isRecording) {
      return 'Lola tinglayapti';
    }
    if (isProcessing) {
      return 'Lola tushunyapti';
    }
    if (isDone) {
      return isNoteSuggestion ? 'Kundalik yozuvi tayyor' : 'Vazifa tayyor';
    }
    if (isError) {
      return 'Lola bu safar tushunmadi';
    }
    return 'Mikrofonga bosib gapiring';
  }

  String _statusBody({
    required bool isRecording,
    required bool isProcessing,
    required bool isDone,
    required bool isError,
    required bool isNoteSuggestion,
    required AiSuggestion? suggestion,
  }) {
    if (isRecording) {
      return 'Gapingiz tugagach, tugmani yana bir marta bosing.';
    }
    if (isProcessing) {
      return 'Aytganingizdan vazifa yoki kundalik yozuvini tayyorlayapman.';
    }
    if (isDone) {
      final assistantReply = suggestion?.assistantReply?.trim() ?? '';
      if (assistantReply.isNotEmpty) {
        return assistantReply;
      }
      return isNoteSuggestion
          ? 'Lola yozuvni saqlashga tayyorlab qo‘ydi.'
          : 'Lola eslatmani saqlashga tayyorlab qo‘ydi.';
    }
    if (isError) {
      return 'Qaytadan sekinroq aytsangiz, yaxshiroq tushunib olaman.';
    }
    return 'Kotiba AI sizni ovoz orqali tushunadi va kerakli vazifani tayyorlaydi.';
  }
}

class _VoicePresenceCard extends StatelessWidget {
  const _VoicePresenceCard({
    required this.isRecording,
    required this.isProcessing,
    required this.isDone,
    required this.isError,
    required this.body,
  });

  final bool isRecording;
  final bool isProcessing;
  final bool isDone;
  final bool isError;
  final String body;

  @override
  Widget build(BuildContext context) {
    final icon = isError
        ? Icons.error_outline_rounded
        : isDone
            ? Icons.check_circle_outline_rounded
            : isProcessing
                ? Icons.auto_awesome_rounded
                : isRecording
                    ? Icons.hearing_rounded
                    : Icons.graphic_eq_rounded;

    final accent = isError ? Colors.red : AppColors.warmPrimary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.warmBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.warmPrimaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              body,
              style: const TextStyle(
                color: AppColors.warmMuted,
                height: 1.5,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestionSummaryCard extends StatelessWidget {
  const _SuggestionSummaryCard({
    required this.suggestion,
    required this.isNoteSuggestion,
    required this.categoryLabelBuilder,
  });

  final AiSuggestion suggestion;
  final bool isNoteSuggestion;
  final String Function(String category) categoryLabelBuilder;

  @override
  Widget build(BuildContext context) {
    final subtitle = isNoteSuggestion
        ? (suggestion.noteBody?.isNotEmpty ?? false)
            ? suggestion.noteBody!
            : 'Kundalik yozuvi sifatida saqlanadi'
        : '${categoryLabelBuilder(suggestion.category)}  -  '
            '${suggestion.suggestedHour.toString().padLeft(2, '0')}:'
            '${suggestion.suggestedMinute.toString().padLeft(2, '0')}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warmPrimaryLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.warmBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(
                Icons.auto_awesome_rounded,
                color: AppColors.warmPrimary,
                size: 16,
              ),
              SizedBox(width: 6),
              Text(
                'Lola tayyorlagani',
                style: TextStyle(
                  color: AppColors.warmPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            suggestion.title,
            style: const TextStyle(
              color: AppColors.warmText,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.warmMuted,
              fontSize: 13,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
