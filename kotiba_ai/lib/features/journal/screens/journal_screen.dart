import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../dashboard/provider/dashboard_provider.dart';
import '../models/journal_entry.dart';
import '../provider/journal_provider.dart';

class JournalScreen extends ConsumerWidget {
  const JournalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(journalEntriesProvider);
    final dashboardAsync = ref.watch(dashboardSummaryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Kundaligim')),
      body: RefreshIndicator(
        onRefresh: () => refreshJournal(ref),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          children: [
            dashboardAsync.when(
              loading: () => const _InfoCard(
                title: 'Kechki maslahat',
                body: 'Kundalik bo\'yicha maslahat tayyorlanmoqda...',
                loading: true,
              ),
              error: (_, __) => const _InfoCard(
                title: 'Kechki maslahat',
                body: 'Kundalik bo\'yicha tavsiya hozircha yuklanmadi.',
              ),
              data: (summary) => _InfoCard(
                title: 'Kechki maslahat',
                body: summary.weeklyReport.isNotEmpty
                    ? summary.weeklyReport
                    : summary.dailyBriefing,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'So\'nggi yozuvlar',
              style: TextStyle(
                color: AppColors.warmText,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            notesAsync.when(
              loading: () => const _InfoCard(
                title: 'Kundalik',
                body: 'Yozuvlar yuklanmoqda...',
                loading: true,
              ),
              error: (error, _) => _InfoCard(
                title: 'Kundalik',
                body: 'Yozuvlar yuklanmadi: $error',
              ),
              data: (notes) {
                if (notes.isEmpty) {
                  return const _EmptyJournalCard();
                }
                return Column(
                  children:
                      notes.map((entry) => _JournalTile(entry: entry)).toList(),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showJournalEditorSheet(context, ref),
        icon: const Icon(Icons.edit_note_rounded),
        label: const Text('Yozuv qo\'shish'),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.body,
    this.loading = false,
  });

  final String title;
  final String body;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.warmBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (loading) ...[
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
          ] else ...[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.warmPrimaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                size: 18,
                color: AppColors.warmPrimary,
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.warmText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  body,
                  style: const TextStyle(
                    color: AppColors.warmMuted,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyJournalCard extends StatelessWidget {
  const _EmptyJournalCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.warmBorder),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.menu_book_rounded,
            size: 42,
            color: AppColors.warmPrimary,
          ),
          SizedBox(height: 14),
          Text(
            'Hozircha kundalik yozilmagan',
            style: TextStyle(
              color: AppColors.warmText,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Bugun nimalar qilganingizni yoki qisqa fikringizni shu yerda saqlab borishingiz mumkin.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.warmMuted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _JournalTile extends ConsumerWidget {
  const _JournalTile({required this.entry});

  final JournalEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateText = entry.createdAt == null
        ? ''
        : DateFormat('d MMM, HH:mm').format(entry.createdAt!);

    return Dismissible(
      key: Key(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.red.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.red),
      ),
      onDismissed: (_) async {
        await ref.read(notesServiceProvider).deleteNote(entry.id);
        await refreshJournal(ref);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppColors.warmCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.warmBorder),
        ),
        child: ListTile(
          onTap: () => _showJournalEditorSheet(
            context,
            ref,
            entry: entry,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          title: Text(
            entry.title.isEmpty ? 'Kundalik' : entry.title,
            style: const TextStyle(
              color: AppColors.warmText,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (entry.body.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  entry.body,
                  style: const TextStyle(
                    color: AppColors.warmMuted,
                    height: 1.45,
                  ),
                ),
              ],
              if (dateText.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  dateText,
                  style: const TextStyle(
                    color: AppColors.warmMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.warmMuted,
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    required this.hint,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: AppColors.warmText),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
      ),
    );
  }
}

Future<void> _showJournalEditorSheet(
  BuildContext context,
  WidgetRef ref, {
  JournalEntry? entry,
}) async {
  final titleCtrl = TextEditingController(text: entry?.title ?? '');
  final bodyCtrl = TextEditingController(text: entry?.body ?? '');

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.warmCard,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.warmBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry == null ? 'Yangi kundalik' : 'Kundalikni tahrirlash',
                style: const TextStyle(
                  color: AppColors.warmText,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              _Field(
                controller: titleCtrl,
                label: 'Sarlavha',
                hint: 'Masalan, Bugungi xulosa',
              ),
              const SizedBox(height: 12),
              _Field(
                controller: bodyCtrl,
                label: 'Matn',
                hint: 'Bugun nimalar bo\'lganini yozing',
                maxLines: 5,
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Bekor qilish'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final title = titleCtrl.text.trim();
                        if (title.isEmpty) {
                          if (!ctx.mounted) return;
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text('Kundalik sarlavhasini kiriting'),
                            ),
                          );
                          return;
                        }

                        final payload = {
                          'title': title,
                          'body': bodyCtrl.text.trim(),
                        };

                        final service = ref.read(notesServiceProvider);
                        if (entry == null) {
                          await service.createNote(payload);
                        } else {
                          await service.updateNote(entry.id, payload);
                        }

                        await refreshJournal(ref);
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                      },
                      child: const Text('Saqlash'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
