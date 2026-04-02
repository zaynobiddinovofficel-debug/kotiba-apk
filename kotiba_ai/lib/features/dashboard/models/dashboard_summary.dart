class DashboardStats {
  const DashboardStats({
    required this.pendingCount,
    required this.completedCount,
    required this.overdueCount,
    required this.todayCount,
  });

  final int pendingCount;
  final int completedCount;
  final int overdueCount;
  final int todayCount;

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      pendingCount: _asInt(json['pendingCount']),
      completedCount: _asInt(json['completedCount']),
      overdueCount: _asInt(json['overdueCount']),
      todayCount: _asInt(json['todayCount']),
    );
  }
}

class DashboardAgendaItem {
  const DashboardAgendaItem({
    required this.id,
    required this.title,
    required this.note,
    required this.locationLabel,
    required this.scheduleAt,
    required this.formattedScheduleAt,
    required this.notifyVoice,
  });

  final String id;
  final String title;
  final String note;
  final String locationLabel;
  final DateTime? scheduleAt;
  final String formattedScheduleAt;
  final bool notifyVoice;

  factory DashboardAgendaItem.fromJson(Map<String, dynamic> json) {
    return DashboardAgendaItem(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString().trim(),
      note: (json['note'] ?? '').toString().trim(),
      locationLabel: (json['locationLabel'] ?? '').toString().trim(),
      scheduleAt: _asDateTime(json['scheduleAt']),
      formattedScheduleAt: (json['formattedScheduleAt'] ?? '').toString().trim(),
      notifyVoice: json['notifyVoice'] == true,
    );
  }
}

class DashboardFinanceSummary {
  const DashboardFinanceSummary({
    required this.dailyTotalFormatted,
    required this.weeklyTotalFormatted,
    required this.monthlyTotalFormatted,
    required this.monthlyIncomeFormatted,
    required this.monthlyLimitFormatted,
    required this.advice,
  });

  final String dailyTotalFormatted;
  final String weeklyTotalFormatted;
  final String monthlyTotalFormatted;
  final String monthlyIncomeFormatted;
  final String monthlyLimitFormatted;
  final String advice;

  factory DashboardFinanceSummary.fromJson(Map<String, dynamic> json) {
    final formatted = _asMap(json['formatted']);
    return DashboardFinanceSummary(
      dailyTotalFormatted: _asString(formatted['dailyTotal'], fallback: '0 so\'m'),
      weeklyTotalFormatted: _asString(formatted['weeklyTotal'], fallback: '0 so\'m'),
      monthlyTotalFormatted:
          _asString(formatted['monthlyTotal'], fallback: '0 so\'m'),
      monthlyIncomeFormatted:
          _asString(formatted['monthlyIncome'], fallback: '0 so\'m'),
      monthlyLimitFormatted:
          _asString(formatted['monthlyLimit'], fallback: '0 so\'m'),
      advice: _asString(
        json['advice'],
        fallback: 'Xarajatlar bo\'yicha hali ma\'lumot yo\'q.',
      ),
    );
  }
}

class DashboardSummary {
  const DashboardSummary({
    required this.stats,
    required this.today,
    required this.tomorrow,
    required this.week,
    required this.dailyBriefing,
    required this.weeklyReport,
    required this.smartSuggestions,
    required this.financeSummary,
  });

  final DashboardStats stats;
  final List<DashboardAgendaItem> today;
  final List<DashboardAgendaItem> tomorrow;
  final List<DashboardAgendaItem> week;
  final String dailyBriefing;
  final String weeklyReport;
  final List<String> smartSuggestions;
  final DashboardFinanceSummary financeSummary;

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    final agenda = _asMap(json['agenda']);
    return DashboardSummary(
      stats: DashboardStats.fromJson(_asMap(json['stats'])),
      today: _asAgendaList(agenda['today']),
      tomorrow: _asAgendaList(agenda['tomorrow']),
      week: _asAgendaList(agenda['week']),
      dailyBriefing: _asString(
        json['dailyBriefing'],
        fallback: 'Bugun uchun reja tayyor emas.',
      ),
      weeklyReport: _asString(
        json['weeklyReport'],
        fallback: 'Haftalik xulosa hozircha tayyor emas.',
      ),
      smartSuggestions: _asStringList(json['smartSuggestions']),
      financeSummary:
          DashboardFinanceSummary.fromJson(_asMap(json['financeSummary'])),
    );
  }

  DashboardAgendaItem? get nearestItem {
    final ordered = [
      ...today,
      ...tomorrow,
      ...week,
    ]..sort((a, b) {
        final aTime = a.scheduleAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bTime = b.scheduleAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return aTime.compareTo(bTime);
      });

    if (ordered.isEmpty) {
      return null;
    }

    for (final item in ordered) {
      if (item.title.isNotEmpty) {
        return item;
      }
    }

    return null;
  }

  List<DashboardAgendaItem> get topPriorities {
    final source = today.isNotEmpty ? today : week;
    return source.take(3).toList();
  }

  String get freeTimeSuggestion {
    if (smartSuggestions.isNotEmpty) {
      return smartSuggestions.first;
    }
    return dailyBriefing;
  }
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is double) return value.round();
  return int.tryParse('${value ?? ''}') ?? 0;
}

String _asString(dynamic value, {String fallback = ''}) {
  if (value is String && value.trim().isNotEmpty) {
    return value.trim();
  }
  return fallback;
}

DateTime? _asDateTime(dynamic value) {
  if (value is String && value.trim().isNotEmpty) {
    try {
      return DateTime.parse(value).toLocal();
    } catch (_) {
      return null;
    }
  }
  return null;
}

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }
  return {};
}

List<DashboardAgendaItem> _asAgendaList(dynamic value) {
  if (value is List) {
    return value
        .whereType<Map>()
        .map((item) => DashboardAgendaItem.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
  return const [];
}

List<String> _asStringList(dynamic value) {
  if (value is List) {
    return value.map((item) => '$item'.trim()).where((item) => item.isNotEmpty).toList();
  }
  return const [];
}
