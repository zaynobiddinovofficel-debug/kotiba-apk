import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/daily_digest_service.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../dashboard/models/dashboard_summary.dart';
import '../../dashboard/provider/dashboard_provider.dart';
import '../../expenses/provider/expenses_provider.dart';
import '../../journal/provider/journal_provider.dart';
import '../../voice/provider/voice_provider.dart';
import '../data/reminder_model.dart';
import '../provider/reminders_provider.dart';

class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen>
    with WidgetsBindingObserver {
  final TtsService _ttsService = TtsService();
  String _displayName = 'Do\'stim';
  bool _isHandlingVoice = false;
  bool _isSpeakingArrival = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadDisplayName();
  }

  Future<void> _loadDisplayName() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(AppConstants.authUserName) ?? '';
    final email = prefs.getString(AppConstants.authUserEmail) ?? '';
    final resolved = _resolveDisplayName(name, email);
    if (!mounted) return;
    setState(() {
      _displayName = resolved;
    });
    unawaited(_handleArrivalVoice());
  }

  String _resolveDisplayName(String name, String email) {
    final raw = name.trim().isNotEmpty ? name.trim() : email.split('@').first;
    if (raw.isEmpty) {
      return 'Do\'stim';
    }

    final cleaned = raw.replaceAll(RegExp(r'[_\-.]+'), ' ').trim();
    final words = cleaned
        .split(RegExp(r'\s+'))
        .where((part) => part.trim().isNotEmpty)
        .map(
          (part) =>
              '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}',
        )
        .toList();

    return words.isEmpty ? 'Do\'stim' : words.join(' ');
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_ttsService.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_handleArrivalVoice());
    }
  }

  Future<void> _refreshEverything() async {
    await ref.read(reminderBackendSyncServiceProvider).syncFromBackend();
    ref.invalidate(dashboardSummaryProvider);
    ref.invalidate(journalEntriesProvider);
    ref.invalidate(expensesListProvider);

    await Future.wait([
      ref.read(dashboardSummaryProvider.future).then((_) {}),
      ref.read(journalEntriesProvider.future).then((_) {}).catchError((_) {}),
      ref.read(expensesListProvider.future).then((_) {}).catchError((_) {}),
    ]);

    unawaited(ref.read(dailyDigestServiceProvider).refreshAndScheduleDigests());
  }

  Future<void> _handleArrivalVoice() async {
    if (!mounted || _isSpeakingArrival) {
      return;
    }

    _isSpeakingArrival = true;
    try {
      final digestService = ref.read(dailyDigestServiceProvider);
      final spokePending = await digestService.speakPendingPromptIfAny();
      if (spokePending || !mounted) {
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      final todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final greetedAt = prefs.getString(AppConstants.homeGreetingDate) ?? '';
      if (greetedAt == todayKey) {
        return;
      }

      await _ttsService.speak(
        'Assalomu alaykum, $_displayName. Bugun yoningizdaman.',
      );
      await prefs.setString(AppConstants.homeGreetingDate, todayKey);
    } catch (_) {
      // Home must remain usable even if TTS fails.
    } finally {
      _isSpeakingArrival = false;
    }
  }

  Future<void> _startRecording() async {
    final notifier = ref.read(voiceNotifierProvider.notifier);
    final current = ref.read(voiceNotifierProvider);
    if (current.status == VoiceStatus.recording ||
        current.status == VoiceStatus.processing) {
      return;
    }
    if (current.status == VoiceStatus.done ||
        current.status == VoiceStatus.error) {
      notifier.reset();
    }
    await notifier.startRecording();
  }

  Future<void> _stopRecording() async {
    final current = ref.read(voiceNotifierProvider);
    if (current.status != VoiceStatus.recording) {
      return;
    }
    await ref.read(voiceNotifierProvider.notifier).stopAndProcess();
  }

  Future<void> _toggleRecording() async {
    final current = ref.read(voiceNotifierProvider);
    if (current.status == VoiceStatus.recording) {
      await _stopRecording();
      return;
    }
    await _startRecording();
  }

  Future<void> _handleVoiceCompleted(VoiceState state) async {
    if (_isHandlingVoice) {
      return;
    }

    _isHandlingVoice = true;
    try {
      try {
        await _refreshEverything();
      } catch (_) {}

      final reply = state.assistantReply.trim().isNotEmpty
          ? state.assistantReply.trim()
          : _voiceHelperText(state);

      if (reply.isNotEmpty) {
        try {
          await _ttsService.speak(reply);
        } catch (_) {
          _showVoiceError('Kotiba hozir gapira olmadi');
        }
      }
    } finally {
      _isHandlingVoice = false;
    }
  }

  void _showVoiceError(String? error) {
    if (!mounted) return;
    final message = (error ?? '').trim();
    if (message.isEmpty) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _voiceHelperText(VoiceState state) {
    switch (state.status) {
      case VoiceStatus.recording:
        return 'Lola tinglayapti...';
      case VoiceStatus.processing:
        return 'Lola tushunyapti...';
      case VoiceStatus.done:
        return 'Bajarildi';
      case VoiceStatus.error:
        return 'Qaytadan urinib ko\'ring';
      case VoiceStatus.idle:
        return 'Gapiring...';
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<List<Reminder>>>(remindersStreamProvider, (_, next) {
      next.whenData((reminders) {
        final active = reminders.where((r) => !r.isCompleted).toList();
        unawaited(
          ref.read(foregroundReminderCoordinatorProvider).sync(active),
        );
      });
    });

    ref.listen<VoiceState>(voiceNotifierProvider, (previous, next) {
      final previousStatus = previous?.status;
      if (previousStatus != VoiceStatus.done &&
          next.status == VoiceStatus.done) {
        unawaited(_handleVoiceCompleted(next));
      }
      if (previousStatus != VoiceStatus.error &&
          next.status == VoiceStatus.error) {
        _showVoiceError(next.error);
      }
    });

    final remindersAsync = ref.watch(remindersStreamProvider);
    final dashboardAsync = ref.watch(dashboardSummaryProvider);
    final voiceState = ref.watch(voiceNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kotiba AI'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => Navigator.of(context).pushNamed('/settings'),
            tooltip: 'Sozlamalar',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshEverything,
        child: remindersAsync.when(
          loading: () => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 170),
            children: const [
              SizedBox(height: 220),
              Center(child: CircularProgressIndicator()),
            ],
          ),
          error: (e, _) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 170),
            children: [
              const SizedBox(height: 220),
              Center(
                child: Text(
                  'Yuklanmadi: $e',
                  style: const TextStyle(color: AppColors.warmMuted),
                ),
              ),
            ],
          ),
          data: (reminders) {
            final active = reminders.where((r) => !r.isCompleted).toList()
              ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
            unawaited(
              ref.read(foregroundReminderCoordinatorProvider).sync(active),
            );

            return _HomeContent(
              displayName: _displayName,
              reminders: active,
              summary: dashboardAsync.valueOrNull,
              onOpenDailyPlan: () =>
                  Navigator.of(context).pushNamed('/daily-plan'),
              onOpenTasks: () => Navigator.of(context).pushNamed('/tasks'),
            );
          },
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _VoiceDock(
        helperText: _voiceHelperText(voiceState),
        state: voiceState,
        onTap: _toggleRecording,
        onLongPressStart: (_) => _startRecording(),
        onLongPressEnd: (_) => _stopRecording(),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({
    required this.displayName,
    required this.reminders,
    required this.summary,
    required this.onOpenDailyPlan,
    required this.onOpenTasks,
  });

  final String displayName;
  final List<Reminder> reminders;
  final DashboardSummary? summary;
  final VoidCallback onOpenDailyPlan;
  final VoidCallback onOpenTasks;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 170),
      children: [
        _GreetingSection(
          displayName: displayName,
          summary: summary,
          reminders: reminders,
        ),
        const SizedBox(height: 28),
        _MainSectionsGrid(
          onOpenDailyPlan: onOpenDailyPlan,
          onOpenTasks: onOpenTasks,
        ),
        const SizedBox(height: 28),
        _PrioritySection(
          summary: summary,
          reminders: reminders,
        ),
      ],
    );
  }
}

class _GreetingSection extends StatelessWidget {
  const _GreetingSection({
    required this.displayName,
    required this.summary,
    required this.reminders,
  });

  final String displayName;
  final DashboardSummary? summary;
  final List<Reminder> reminders;

  @override
  Widget build(BuildContext context) {
    final nearest = summary?.nearestItem;
    final fallbackReminder = reminders.isNotEmpty ? reminders.first : null;
    final title = nearest?.title ?? fallbackReminder?.title ?? 'Vazifa yo\'q';
    final time = nearest?.formattedScheduleAt.isNotEmpty == true
        ? nearest!.formattedScheduleAt
        : fallbackReminder == null
            ? ''
            : DateFormat('d-MMM, HH:mm').format(fallbackReminder.scheduledAt);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Assalomu alaykum,\n$displayName',
          style: const TextStyle(
            color: AppColors.warmText,
            fontSize: 30,
            fontWeight: FontWeight.w700,
            height: 1.16,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Bugun asosiy vazifangiz: $title',
          style: const TextStyle(
            color: AppColors.warmMuted,
            fontSize: 17,
            height: 1.55,
          ),
        ),
        if (time.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            'Vaqti $time',
            style: const TextStyle(
              color: AppColors.warmMuted,
              fontSize: 15,
              height: 1.45,
            ),
          ),
        ],
      ],
    );
  }
}

class _MainSectionsGrid extends StatelessWidget {
  const _MainSectionsGrid({
    required this.onOpenDailyPlan,
    required this.onOpenTasks,
  });

  final VoidCallback onOpenDailyPlan;
  final VoidCallback onOpenTasks;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 14,
      mainAxisSpacing: 14,
      childAspectRatio: 1.45,
      children: [
        _SectionTile(
          title: 'Bugungi reja',
          subtitle: 'Bugun',
          icon: Icons.wb_sunny_outlined,
          onTap: onOpenDailyPlan,
        ),
        _SectionTile(
          title: 'Vazifalarim',
          subtitle: 'Barchasi',
          icon: Icons.checklist_rounded,
          onTap: onOpenTasks,
        ),
        _SectionTile(
          title: 'Xarajatlarim',
          subtitle: 'Kirim-chiqim',
          icon: Icons.account_balance_wallet_outlined,
          onTap: () => Navigator.of(context).pushNamed('/expenses'),
        ),
        _SectionTile(
          title: 'Kundaligim',
          subtitle: 'Yozuvlar',
          icon: Icons.menu_book_outlined,
          onTap: () => Navigator.of(context).pushNamed('/journal'),
        ),
      ],
    );
  }
}

class _SectionTile extends StatelessWidget {
  const _SectionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Ink(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.warmCard,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.warmBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.warmPrimaryLight,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.warmPrimary),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.warmText,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.warmMuted,
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrioritySection extends StatelessWidget {
  const _PrioritySection({
    required this.summary,
    required this.reminders,
  });

  final DashboardSummary? summary;
  final List<Reminder> reminders;

  @override
  Widget build(BuildContext context) {
    final nearest = summary?.nearestItem;
    final fallback = reminders.isNotEmpty ? reminders.first : null;
    final title =
        nearest?.title ?? fallback?.title ?? 'Bugun uchun vazifa yo\'q';
    final time = nearest?.formattedScheduleAt.isNotEmpty == true
        ? nearest!.formattedScheduleAt
        : fallback == null
            ? ''
            : DateFormat('d-MMM, HH:mm').format(fallback.scheduledAt);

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
          const Text(
            'Bugungi ustuvor ishlar',
            style: TextStyle(
              color: AppColors.warmText,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            time.isEmpty ? title : '$title — $time',
            style: const TextStyle(
              color: AppColors.warmText,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyTasksSection extends StatelessWidget {
  const _EmptyTasksSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.warmBorder),
      ),
      child: const Text(
        'Hozircha vazifa yo\'q. Pastdagi mikrofon orqali birinchi vazifangizni ayting.',
        style: TextStyle(
          color: AppColors.warmMuted,
          fontSize: 15,
          height: 1.6,
        ),
      ),
    );
  }
}

class _TaskRow extends ConsumerWidget {
  const _TaskRow({
    required this.reminder,
    this.compact = false,
  });

  final Reminder reminder;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeText = DateFormat('HH:mm').format(reminder.scheduledAt);
    final dateText = DateFormat('d MMM').format(reminder.scheduledAt);

    return Dismissible(
      key: Key('${reminder.id}_${compact ? 'sheet' : 'home'}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: EdgeInsets.only(bottom: compact ? 0 : 12),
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
        margin: EdgeInsets.only(bottom: compact ? 0 : 12),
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
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$timeText  •  $dateText',
                    style: const TextStyle(
                      color: AppColors.warmMuted,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            InkWell(
              onTap: () {
                ref
                    .read(remindersNotifierProvider.notifier)
                    .markCompleted(reminder);
              },
              borderRadius: BorderRadius.circular(24),
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(
                  Icons.check_circle_outline_rounded,
                  color: AppColors.warmPrimary,
                  size: 28,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoiceDock extends StatelessWidget {
  const _VoiceDock({
    required this.helperText,
    required this.state,
    required this.onTap,
    required this.onLongPressStart,
    required this.onLongPressEnd,
  });

  final String helperText;
  final VoiceState state;
  final Future<void> Function() onTap;
  final GestureLongPressStartCallback onLongPressStart;
  final GestureLongPressEndCallback onLongPressEnd;

  @override
  Widget build(BuildContext context) {
    final isBusy = state.status == VoiceStatus.processing;
    final isRecording = state.status == VoiceStatus.recording;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.warmCard,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.warmBorder),
          ),
          child: Text(
            helperText,
            style: const TextStyle(
              color: AppColors.warmMuted,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: isBusy ? null : () => onTap(),
          onLongPressStart: isBusy ? null : onLongPressStart,
          onLongPressEnd: isBusy ? null : onLongPressEnd,
          child: SizedBox.square(
            dimension: 78,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              decoration: BoxDecoration(
                color: isRecording
                    ? AppColors.warmPrimaryDark
                    : AppColors.warmPrimary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.warmPrimary.withValues(alpha: 0.18),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipOval(
                child: Material(
                  color: Colors.transparent,
                  child: Center(
                    child: isBusy
                        ? const SizedBox(
                            width: 28,
                            height: 28,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            isRecording
                                ? Icons.stop_rounded
                                : Icons.mic_rounded,
                            color: Colors.white,
                            size: 32,
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SheetContainer extends StatelessWidget {
  const _SheetContainer({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: AppColors.warmBorder),
      ),
      child: child,
    );
  }
}

class _SheetTitle extends StatelessWidget {
  const _SheetTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.warmText,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
