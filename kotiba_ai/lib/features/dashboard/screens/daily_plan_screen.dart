import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../provider/dashboard_provider.dart';

class DailyPlanScreen extends ConsumerWidget {
  const DailyPlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dashboardSummaryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Bugungi reja')),
      body: summaryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text(
            'Reja yuklanmadi',
            style: const TextStyle(color: AppColors.warmMuted),
          ),
        ),
        data: (summary) {
          final priorities = summary.topPriorities;
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _SectionCard(
                title: 'Bugungi asosiy yo\'nalish',
                child: Text(
                  summary.dailyBriefing,
                  style: const TextStyle(
                    color: AppColors.warmMuted,
                    fontSize: 16,
                    height: 1.6,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _SectionCard(
                title: 'Eng yaqin eslatma',
                child: Text(
                  summary.nearestItem == null
                      ? 'Hozircha yaqin vazifa yo\'q.'
                      : '${summary.nearestItem!.title} — ${summary.nearestItem!.formattedScheduleAt}',
                  style: const TextStyle(
                    color: AppColors.warmText,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _SectionCard(
                title: 'Ustuvor 3 ta ish',
                child: priorities.isEmpty
                    ? const Text(
                        'Bugun uchun aniq ustuvor ish ko\'rinmayapti.',
                        style: TextStyle(
                          color: AppColors.warmMuted,
                          fontSize: 15,
                          height: 1.6,
                        ),
                      )
                    : Column(
                        children: priorities
                            .map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      margin: const EdgeInsets.only(
                                        top: 8,
                                        right: 12,
                                      ),
                                      decoration: const BoxDecoration(
                                        color: AppColors.warmPrimary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        item.formattedScheduleAt.isEmpty
                                            ? item.title
                                            : '${item.title} — ${item.formattedScheduleAt}',
                                        style: const TextStyle(
                                          color: AppColors.warmText,
                                          fontSize: 16,
                                          height: 1.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.warmBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.warmText,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
