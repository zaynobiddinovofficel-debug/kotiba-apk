import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/dashboard/models/dashboard_summary.dart';
import '../../features/dashboard/services/dashboard_service.dart';
import '../constants/app_constants.dart';
import 'alarm_service.dart';
import 'tts_service.dart';

final dailyDigestServiceProvider = Provider<DailyDigestService>((ref) {
  return DailyDigestService();
});

class DailyDigestService {
  DailyDigestService({
    DashboardService? dashboardService,
    AlarmService? alarmService,
    TtsService? ttsService,
  })  : _dashboardService = dashboardService ?? DashboardService(),
        _alarmService = alarmService ?? AlarmService(),
        _ttsService = ttsService ?? TtsService();

  final DashboardService _dashboardService;
  final AlarmService _alarmService;
  final TtsService _ttsService;

  Future<void> refreshAndScheduleDigests() async {
    final payload = await _dashboardService.getSummary();
    final summary = DashboardSummary.fromJson(payload);
    final prefs = await SharedPreferences.getInstance();

    final morningDigest = _buildMorningDigest(summary);
    final eveningDigest = _buildEveningDigest(summary);

    await prefs.setString(AppConstants.morningDigestTitle, morningDigest.title);
    await prefs.setString(AppConstants.morningDigestBody, morningDigest.body);
    await prefs.setString(AppConstants.eveningDigestTitle, eveningDigest.title);
    await prefs.setString(AppConstants.eveningDigestBody, eveningDigest.body);

    await _scheduleFromPreferences(prefs);
  }

  Future<void> scheduleFromStoredPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await _scheduleFromPreferences(prefs);
  }

  Future<bool> speakPendingPromptIfAny() async {
    final prefs = await SharedPreferences.getInstance();
    final title =
        prefs.getString(AppConstants.pendingVoicePromptTitle)?.trim() ?? '';
    final body =
        prefs.getString(AppConstants.pendingVoicePromptBody)?.trim() ?? '';

    if (title.isEmpty && body.isEmpty) {
      return false;
    }

    await prefs.remove(AppConstants.pendingVoicePromptTitle);
    await prefs.remove(AppConstants.pendingVoicePromptBody);

    final speech = [
      title,
      body,
    ].where((part) => part.trim().isNotEmpty).join('. ').trim();

    if (speech.isEmpty) {
      return false;
    }

    try {
      await _ttsService.speak(speech);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _scheduleFromPreferences(SharedPreferences prefs) async {
    final morningHour = prefs.getInt(AppConstants.briefingHour) ??
        AppConstants.defaultBriefingHour;
    final eveningHour = prefs.getInt(AppConstants.eveningSummaryHour) ??
        AppConstants.defaultEveningSummaryHour;

    await _alarmService.cancelAlarm(AppConstants.morningDigestAlarmId);
    await _alarmService.cancelAlarm(AppConstants.eveningDigestAlarmId);

    await _alarmService.scheduleDigestAlarm(
      alarmId: AppConstants.morningDigestAlarmId,
      scheduledAt: _nextOccurrenceAtHour(morningHour),
      digestType: AppConstants.morningDigestType,
    );

    await _alarmService.scheduleDigestAlarm(
      alarmId: AppConstants.eveningDigestAlarmId,
      scheduledAt: _nextOccurrenceAtHour(eveningHour),
      digestType: AppConstants.eveningDigestType,
    );
  }

  DateTime _nextOccurrenceAtHour(int hour) {
    final now = DateTime.now();
    var candidate = DateTime(now.year, now.month, now.day, hour);
    if (!candidate.isAfter(now)) {
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }

  _DigestContent _buildMorningDigest(DashboardSummary summary) {
    final nearest = summary.nearestItem;
    final bodyParts = <String>[];

    final dailyBriefing = summary.dailyBriefing.trim();
    if (dailyBriefing.isNotEmpty) {
      bodyParts.add(dailyBriefing);
    }

    if (nearest != null && nearest.title.isNotEmpty) {
      final nearestText = nearest.formattedScheduleAt.isNotEmpty
          ? 'Eng yaqin vazifa ${nearest.title}, ${nearest.formattedScheduleAt}.'
          : 'Eng yaqin vazifa ${nearest.title}.';
      bodyParts.add(nearestText);
    }

    final suggestion = summary.freeTimeSuggestion.trim();
    if (suggestion.isNotEmpty && suggestion != dailyBriefing) {
      bodyParts.add(suggestion);
    }

    return _DigestContent(
      title: 'Hayrli tong!',
      body: bodyParts.isEmpty
          ? 'Bugun uchun reja tayyor emas. Yangi vazifa bersangiz, kuningizni tartibga solaman.'
          : bodyParts.join(' '),
    );
  }

  _DigestContent _buildEveningDigest(DashboardSummary summary) {
    if (summary.stats.todayCount == 0 &&
        summary.stats.completedCount == 0 &&
        summary.stats.pendingCount == 0) {
      return const _DigestContent(
        title: 'Kechki maslahat',
        body:
            'Bugun hech qanday vazifa ko\'rinmadi. Ertaga task bersangiz, kuningizni tartibga solishda yordam beraman.',
      );
    }

    final parts = <String>[
      'Bugun ${summary.stats.todayCount} ta vazifa rejalandi, ${summary.stats.completedCount} tasi bajarildi.',
    ];

    if (summary.stats.pendingCount > 0) {
      parts.add('${summary.stats.pendingCount} ta vazifa hali ochiq turibdi.');
    }

    final financeAdvice = summary.financeSummary.advice.trim();
    if (financeAdvice.isNotEmpty) {
      parts.add(financeAdvice);
    }

    if (summary.smartSuggestions.isNotEmpty) {
      parts.add(summary.smartSuggestions.first.trim());
    }

    return _DigestContent(title: 'Kechki maslahat', body: parts.join(' '));
  }
}

class _DigestContent {
  const _DigestContent({required this.title, required this.body});

  final String title;
  final String body;
}
