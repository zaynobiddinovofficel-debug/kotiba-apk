import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../data/reminder_model.dart';
import '../provider/reminders_provider.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remindersAsync = ref.watch(remindersStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Vazifalarim')),
      body: remindersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text(
            'Vazifalar yuklanmadi',
            style: const TextStyle(color: AppColors.warmMuted),
          ),
        ),
        data: (reminders) {
          final active = reminders.where((r) => !r.isCompleted).toList()
            ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

          if (active.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Hozircha vazifa yo\'q. Pastdagi mikrofon orqali yangi vazifa ayting.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.warmMuted,
                    fontSize: 16,
                    height: 1.6,
                  ),
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            itemCount: active.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final reminder = active[index];
              return _TaskTile(reminder: reminder);
            },
          );
        },
      ),
    );
  }
}

class _TaskTile extends ConsumerWidget {
  const _TaskTile({required this.reminder});

  final Reminder reminder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeText = DateFormat('HH:mm').format(reminder.scheduledAt);
    final dateText = DateFormat('d MMM').format(reminder.scheduledAt);

    return Dismissible(
      key: Key('task_${reminder.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade100,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.red),
      ),
      onDismissed: (_) {
        ref.read(remindersNotifierProvider.notifier).deleteReminder(reminder);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.warmCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.warmBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reminder.title,
                    style: const TextStyle(
                      color: AppColors.warmText,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$timeText • $dateText',
                    style: const TextStyle(
                      color: AppColors.warmMuted,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () {
                ref
                    .read(remindersNotifierProvider.notifier)
                    .markCompleted(reminder);
              },
              icon: const Icon(
                Icons.check_circle_outline_rounded,
                color: AppColors.warmPrimary,
                size: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
