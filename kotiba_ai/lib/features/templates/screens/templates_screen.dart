import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../reminders/provider/reminders_provider.dart';

class _Template {
  final String title;
  final String category;
  final String emoji;
  final int defaultHour;
  final int defaultMinute;

  const _Template({
    required this.title,
    required this.category,
    required this.emoji,
    required this.defaultHour,
    required this.defaultMinute,
  });
}

const _templates = [
  _Template(
    title: 'Dori ichish',
    category: AppConstants.categoryHealth,
    emoji: '💊',
    defaultHour: 9,
    defaultMinute: 0,
  ),
  _Template(
    title: 'Yig\'ilish',
    category: AppConstants.categoryWork,
    emoji: '📋',
    defaultHour: 10,
    defaultMinute: 0,
  ),
  _Template(
    title: 'Sport',
    category: AppConstants.categoryHealth,
    emoji: '🏃',
    defaultHour: 7,
    defaultMinute: 0,
  ),
  _Template(
    title: 'Suv ichish',
    category: AppConstants.categoryHealth,
    emoji: '💧',
    defaultHour: 8,
    defaultMinute: 0,
  ),
  _Template(
    title: 'O\'qish',
    category: AppConstants.categoryPersonal,
    emoji: '📚',
    defaultHour: 20,
    defaultMinute: 0,
  ),
];

class TemplatesScreen extends ConsumerWidget {
  const TemplatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shablonlar')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _templates.length,
        itemBuilder: (context, i) {
          final template = _templates[i];
          return _TemplateCard(
            template: template,
            onTap: () => _showScheduleDialog(context, ref, template),
          );
        },
      ),
    );
  }

  void _showScheduleDialog(
      BuildContext context, WidgetRef ref, _Template template) {
    DateTime selectedDate = DateTime.now();
    TimeOfDay selectedTime =
        TimeOfDay(hour: template.defaultHour, minute: template.defaultMinute);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.warmCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            '${template.emoji} ${template.title}',
            style: const TextStyle(color: AppColors.warmText),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Vaqtni tanlang:',
                style: TextStyle(color: AppColors.warmMuted),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today_rounded, size: 16),
                      label: Text(
                        '${selectedDate.day}.${selectedDate.month}.${selectedDate.year}',
                      ),
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: ctx,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 365)),
                        );
                        if (date != null) {
                          setDialogState(() => selectedDate = date);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.access_time_rounded, size: 16),
                      label: Text(
                        '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
                      ),
                      onPressed: () async {
                        final time = await showTimePicker(
                          context: ctx,
                          initialTime: selectedTime,
                        );
                        if (time != null) {
                          setDialogState(() => selectedTime = time);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Bekor',
                  style: TextStyle(color: AppColors.warmMuted)),
            ),
            ElevatedButton(
              onPressed: () async {
                final scheduledAt = DateTime(
                  selectedDate.year,
                  selectedDate.month,
                  selectedDate.day,
                  selectedTime.hour,
                  selectedTime.minute,
                );
                await ref.read(remindersNotifierProvider.notifier).addReminder(
                      title: template.title,
                      category: template.category,
                      scheduledAt: scheduledAt,
                    );
                if (!ctx.mounted) return;
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${template.title} saqlandi!')),
                );
              },
              child: const Text('Saqlash'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  final _Template template;
  final VoidCallback onTap;

  const _TemplateCard({required this.template, required this.onTap});

  Color get _bgColor {
    switch (template.category) {
      case AppConstants.categoryWork:
        return AppColors.catWorkBg;
      case AppConstants.categoryHealth:
        return AppColors.catHealthBg;
      case AppConstants.categoryPersonal:
        return AppColors.catPersonalBg;
      default:
        return AppColors.warmPrimaryLight;
    }
  }

  Color get _textColor {
    switch (template.category) {
      case AppConstants.categoryWork:
        return AppColors.catWorkText;
      case AppConstants.categoryHealth:
        return AppColors.catHealthText;
      case AppConstants.categoryPersonal:
        return AppColors.catPersonalText;
      default:
        return AppColors.warmPrimaryDark;
    }
  }

  String get _categoryLabel {
    switch (template.category) {
      case AppConstants.categoryWork:
        return 'Ish';
      case AppConstants.categoryHealth:
        return 'Salomatlik';
      case AppConstants.categoryPersonal:
        return 'Shaxsiy';
      default:
        return template.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.warmCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.warmBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: _bgColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(template.emoji, style: const TextStyle(fontSize: 26)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    template.title,
                    style: const TextStyle(
                      color: AppColors.warmText,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$_categoryLabel  •  ${template.defaultHour.toString().padLeft(2, '0')}:${template.defaultMinute.toString().padLeft(2, '0')} default',
                    style: TextStyle(color: _textColor, fontSize: 13),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.warmMuted),
          ],
        ),
      ),
    );
  }
}
