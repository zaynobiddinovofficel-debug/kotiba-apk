import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../provider/voice_provider.dart';
import '../../reminders/provider/reminders_provider.dart';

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

    final title = (voiceState.suggestion?.title.isNotEmpty == true)
        ? voiceState.suggestion!.title
        : voiceState.transcript;
    final category =
        voiceState.suggestion?.category ?? AppConstants.categoryPersonal;

    final scheduledAt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    await ref.read(remindersNotifierProvider.notifier).addReminder(
          title: title,
          category: category,
          scheduledAt: scheduledAt,
        );

    ref.read(voiceNotifierProvider.notifier).reset();
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Eslatma saqlandi!')),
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

    // Apply AI suggestion to time picker if suggestion just arrived
    if (isDone && voiceState.suggestion != null && !_timeWasSetByAi) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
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
        title: const Text('Ovozli eslatma'),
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

            // Mic button with pulse animation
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
                      // Ripple ring
                      Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.warmPrimary.withOpacity(rippleOpacity),
                        ),
                      ),
                      // Main button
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

            // Status label
            Text(
              isRecording
                  ? 'Gapiring...'
                  : isProcessing
                      ? 'Qayta ishlanmoqda...'
                      : isDone
                          ? 'Tayyor!'
                          : isError
                              ? 'Xato yuz berdi'
                              : 'Tugmani bosib gapiring',
              style: TextStyle(
                color: isError ? Colors.red : AppColors.warmMuted,
                fontSize: 16,
              ),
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

            // Transcript box
            if (voiceState.transcript.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.warmCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.warmBorder),
                ),
                child: Text(
                  voiceState.transcript,
                  style: const TextStyle(
                    color: AppColors.warmText,
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
              ),

            if (voiceState.transcript.isNotEmpty) const SizedBox(height: 16),

            // AI suggestion card
            if (voiceState.suggestion != null)
              Container(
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
                        Icon(Icons.auto_awesome_rounded,
                            color: AppColors.warmPrimary, size: 16),
                        SizedBox(width: 6),
                        Text(
                          'AI taklif',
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
                      voiceState.suggestion!.title,
                      style: const TextStyle(
                        color: AppColors.warmText,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_categoryLabel(voiceState.suggestion!.category)}  •  '
                      '${voiceState.suggestion!.suggestedHour.toString().padLeft(2, '0')}'
                      ':${voiceState.suggestion!.suggestedMinute.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                        color: AppColors.warmMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

            const Spacer(),

            // Date/Time picker
            if (hasContent && !isProcessing)
              OutlinedButton.icon(
                onPressed: () => _pickDateTime(context),
                icon: const Icon(Icons.calendar_today_rounded, size: 16),
                label: Text(
                  '${_selectedDate.day}.${_selectedDate.month}.${_selectedDate.year}'
                  '  ${_selectedTime.hour.toString().padLeft(2, '0')}'
                  ':${_selectedTime.minute.toString().padLeft(2, '0')}',
                ),
              ),

            const SizedBox(height: 16),

            // Action buttons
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
}
