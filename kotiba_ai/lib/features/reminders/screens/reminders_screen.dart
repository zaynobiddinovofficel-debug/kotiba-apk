import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../data/reminder_model.dart';
import '../provider/reminders_provider.dart';

class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remindersAsync = ref.watch(remindersStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Eslatmalar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.grid_view_rounded),
            onPressed: () => Navigator.of(context).pushNamed('/templates'),
            tooltip: 'Shablonlar',
          ),
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => Navigator.of(context).pushNamed('/settings'),
            tooltip: 'Sozlamalar',
          ),
        ],
      ),
      body: remindersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Xato: $e')),
        data: (reminders) {
          final active = reminders.where((r) => !r.isCompleted).toList();
          if (active.isEmpty) {
            return _EmptyState();
          }
          return _ReminderList(reminders: active);
        },
      ),
      floatingActionButton: FloatingActionButton.large(
        onPressed: () => Navigator.of(context).pushNamed('/voice'),
        tooltip: 'Yangi eslatma',
        child: const Icon(Icons.mic_rounded, size: 32),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.warmPrimaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              size: 40,
              color: AppColors.warmPrimary,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Eslatmalar yo\'q',
            style: TextStyle(
              color: AppColors.warmText,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Mikrofon tugmasini bosib\nyangi eslatma qo\'shing',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.warmMuted, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _ReminderList extends StatelessWidget {
  final List<Reminder> reminders;

  const _ReminderList({required this.reminders});

  @override
  Widget build(BuildContext context) {
    final today = reminders.where((r) => r.isToday).toList();
    final tomorrow = reminders.where((r) => r.isTomorrow).toList();
    final upcoming = reminders.where((r) => r.isUpcoming).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: [
        if (today.isNotEmpty) ...[
          _SectionHeader(label: 'BUGUN'),
          ...today.map((r) => _ReminderCard(reminder: r)),
        ],
        if (tomorrow.isNotEmpty) ...[
          _SectionHeader(label: 'ERTAGA'),
          ...tomorrow.map((r) => _ReminderCard(reminder: r)),
        ],
        if (upcoming.isNotEmpty) ...[
          _SectionHeader(label: 'KEYINGI'),
          ...upcoming.map((r) => _ReminderCard(reminder: r)),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;

  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.warmMuted,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _ReminderCard extends ConsumerWidget {
  final Reminder reminder;

  const _ReminderCard({required this.reminder});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeFormat = DateFormat('HH:mm');
    final dateFormat = DateFormat('d MMM');

    return Dismissible(
      key: Key(reminder.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.red),
      ),
      onDismissed: (_) {
        ref.read(remindersNotifierProvider.notifier).deleteReminder(reminder);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppColors.warmCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.warmBorder),
        ),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: reminder.categoryBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _categoryIcon(reminder.category),
              color: reminder.categoryDot,
              size: 20,
            ),
          ),
          title: Text(
            reminder.title,
            style: const TextStyle(
              color: AppColors.warmText,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: reminder.categoryBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: reminder.categoryDot,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        reminder.categoryLabel,
                        style: TextStyle(
                          color: reminder.categoryText,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.access_time_rounded,
                    size: 12, color: AppColors.warmMuted),
                const SizedBox(width: 2),
                Text(
                  '${timeFormat.format(reminder.scheduledAt)}  ${dateFormat.format(reminder.scheduledAt)}',
                  style: const TextStyle(
                      color: AppColors.warmMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          trailing: IconButton(
            icon: const Icon(Icons.check_circle_outline_rounded,
                color: AppColors.warmMuted),
            onPressed: () {
              ref
                  .read(remindersNotifierProvider.notifier)
                  .markCompleted(reminder);
            },
          ),
        ),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case AppConstants.categoryWork:
        return Icons.work_outline_rounded;
      case AppConstants.categoryHealth:
        return Icons.favorite_outline_rounded;
      case AppConstants.categoryPersonal:
        return Icons.person_outline_rounded;
      default:
        return Icons.circle_outlined;
    }
  }
}
