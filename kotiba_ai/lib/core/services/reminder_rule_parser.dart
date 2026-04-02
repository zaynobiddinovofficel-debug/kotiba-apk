import 'ai_service.dart';
import '../constants/app_constants.dart';
import 'reminder_text_normalizer.dart';

class ReminderRuleParser {
  ReminderRuleParser({ReminderTextNormalizer? normalizer})
      : _normalizer = normalizer ?? ReminderTextNormalizer();

  final ReminderTextNormalizer _normalizer;

  static const Map<String, int> _wordNumbers = {
    'bir': 1,
    'ikki': 2,
    'uch': 3,
    "to'rt": 4,
    'tort': 4,
    'besh': 5,
    'olti': 6,
    'yetti': 7,
    'sakkiz': 8,
    "to'qqiz": 9,
    'toqqiz': 9,
    "o'n": 10,
    'on': 10,
    "o'n bir": 11,
    'on bir': 11,
    "o'n ikki": 12,
    'on ikki': 12,
  };

  static const Map<String, int> _weekdays = {
    'dushanba': DateTime.monday,
    'seshanba': DateTime.tuesday,
    'chorshanba': DateTime.wednesday,
    'payshanba': DateTime.thursday,
    'juma': DateTime.friday,
    'shanba': DateTime.saturday,
    'yakshanba': DateTime.sunday,
  };

  AiSuggestion? parse(String rawText, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final text = _normalizer.normalize(rawText);

    final relativeSchedule = _extractRelativeSchedule(text, reference);
    final absoluteSchedule = relativeSchedule == null
        ? _extractAbsoluteSchedule(text, reference)
        : null;
    final suggestedAt = relativeSchedule ?? absoluteSchedule;

    final title = _extractTitle(text);
    if (title.isEmpty && suggestedAt == null) {
      return null;
    }

    final plannedAt = suggestedAt ??
        DateTime(
          reference.year,
          reference.month,
          reference.day,
          AppConstants.defaultReminderHour,
          AppConstants.defaultReminderMinute,
        );

    final remindBeforeMinutes = _extractRemindBefore(text);
    final repeatType = _extractRepeatType(text);

    return AiSuggestion(
      title: title.isEmpty ? 'Eslatma' : title,
      category: _detectCategory(title, text),
      suggestedHour: plannedAt.hour,
      suggestedMinute: plannedAt.minute,
      suggestedDayOffset: _dayOffset(reference, plannedAt),
      note: null,
      remindBeforeMinutes: remindBeforeMinutes,
      isRepeating: repeatType != null,
      repeatType: repeatType,
      normalizedText: text,
      source: 'rules',
      confidence: 0.86,
    );
  }

  DateTime? _extractRelativeSchedule(String text, DateTime reference) {
    final match = RegExp(
      r"\b([\d]+|bir|ikki|uch|to'rt|tort|besh|olti|yetti|sakkiz|to'qqiz|toqqiz|o'n|on)\s*(minut|daqiqa|soat|kun)\s*(dan|da)?\s*(keyin|so'ng|song)\b",
    ).firstMatch(text);

    if (match == null) return null;

    final value = _parseNumber(match.group(1));
    final unit = match.group(2);
    if (value == null || unit == null) return null;

    switch (unit) {
      case 'minut':
      case 'daqiqa':
        return reference.add(Duration(minutes: value));
      case 'soat':
        return reference.add(Duration(hours: value));
      case 'kun':
        return reference.add(Duration(days: value));
      default:
        return null;
    }
  }

  DateTime? _extractAbsoluteSchedule(String text, DateTime reference) {
    final baseDate = _extractBaseDate(text, reference);
    final time = _extractClockTime(text);
    final dayPartDefaultHour = _extractDayPartDefaultHour(text);

    if (baseDate == null && time == null && dayPartDefaultHour == null) {
      return null;
    }

    final date = baseDate ?? reference;
    final resolvedHour =
        time?.$1 ?? dayPartDefaultHour ?? AppConstants.defaultReminderHour;
    final resolvedMinute = time?.$2 ?? 0;

    var scheduled = DateTime(
      date.year,
      date.month,
      date.day,
      resolvedHour,
      resolvedMinute,
    );

    if (baseDate == null && scheduled.isBefore(reference)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    return scheduled;
  }

  DateTime? _extractBaseDate(String text, DateTime reference) {
    if (text.contains('indin')) {
      return DateTime(reference.year, reference.month, reference.day)
          .add(const Duration(days: 2));
    }
    if (text.contains('ertaga')) {
      return DateTime(reference.year, reference.month, reference.day)
          .add(const Duration(days: 1));
    }
    if (text.contains('bugun')) {
      return DateTime(reference.year, reference.month, reference.day);
    }

    for (final entry in _weekdays.entries) {
      if (text.contains(entry.key)) {
        var offset = (entry.value - reference.weekday) % 7;
        if (offset < 0) offset += 7;
        return DateTime(reference.year, reference.month, reference.day)
            .add(Duration(days: offset));
      }
    }
    return null;
  }

  (int, int)? _extractClockTime(String text) {
    final halfWordMatch = RegExp(
      r"\b(bir|ikki|uch|to'rt|tort|besh|olti|yetti|sakkiz|to'qqiz|toqqiz|o'n|on)\s+yarimda\b",
    ).firstMatch(text);
    if (halfWordMatch != null) {
      final hour = _parseNumber(halfWordMatch.group(1));
      if (hour != null) {
        return (_applyDayPart(hour, text), 30);
      }
    }

    final explicit = RegExp(
      r"\b(?:soat\s*)?(\d{1,2})(?:[:.](\d{2}))?\s*da\b|\bsoat\s*(\d{1,2})(?:[:.](\d{2}))?\b",
    ).firstMatch(text);
    if (explicit != null) {
      final hourRaw = explicit.group(1) ?? explicit.group(3);
      final minuteRaw = explicit.group(2) ?? explicit.group(4);
      final hour = int.tryParse(hourRaw ?? '');
      if (hour != null) {
        return (_applyDayPart(hour, text), int.tryParse(minuteRaw ?? '') ?? 0);
      }
    }

    final wordHourPatterns = <MapEntry<RegExp, int>>[
      MapEntry(RegExp(r"\bo'nda\b|\bonda\b"), 10),
      MapEntry(RegExp(r"\bto'qqizda\b|\btoqqizda\b"), 9),
      MapEntry(RegExp(r"\bsakkizda\b"), 8),
      MapEntry(RegExp(r"\byettida\b"), 7),
      MapEntry(RegExp(r"\boltida\b"), 6),
      MapEntry(RegExp(r"\bbeshda\b"), 5),
      MapEntry(RegExp(r"\bto'rtda\b|\btortda\b"), 4),
      MapEntry(RegExp(r"\buchda\b"), 3),
      MapEntry(RegExp(r"\bikkida\b"), 2),
      MapEntry(RegExp(r"\bbirda\b"), 1),
    ];

    for (final entry in wordHourPatterns) {
      if (entry.key.hasMatch(text)) {
        return (_applyDayPart(entry.value, text), 0);
      }
    }
    return null;
  }

  int? _extractDayPartDefaultHour(String text) {
    if (text.contains('tong')) return 6;
    if (text.contains('ertalab')) return 9;
    if (text.contains('tush')) return 14;
    if (text.contains('kechqurun')) return 19;
    if (text.contains('kechki')) return 20;
    return null;
  }

  int _extractRemindBefore(String text) {
    final match = RegExp(
      r"\b([\d]+|bir|ikki|uch|to'rt|tort|besh|olti|yetti|sakkiz|to'qqiz|toqqiz|o'n|on)\s*(minut|daqiqa|soat|kun)\s*oldin\b",
    ).firstMatch(text);

    if (match == null) return 0;

    final value = _parseNumber(match.group(1));
    final unit = match.group(2);
    if (value == null || unit == null) return 0;

    switch (unit) {
      case 'minut':
      case 'daqiqa':
        return value;
      case 'soat':
        return value * 60;
      case 'kun':
        return value * 24 * 60;
      default:
        return 0;
    }
  }

  String? _extractRepeatType(String text) {
    if (text.contains('har kuni')) return AppConstants.repeatDaily;
    if (text.contains('har hafta')) return AppConstants.repeatWeekly;
    return null;
  }

  String _extractTitle(String text) {
    final withoutSchedule = text
        .replaceAll(RegExp(r"\bertaga\b|\bindin\b|\bbugun\b"), ' ')
        .replaceAll(RegExp(r"\bkechki\b|\bkechqurun\b|\bertalabki\b|\bertalab\b|\btong\b|\btush\b"), ' ')
        .replaceAll(RegExp(r"\bdushanba\b|\bseshanba\b|\bchorshanba\b|\bpayshanba\b|\bjuma\b|\bshanba\b|\byakshanba\b"), ' ')
        .replaceAll(RegExp(r"\b([\d]+|bir|ikki|uch|to'rt|tort|besh|olti|yetti|sakkiz|to'qqiz|toqqiz|o'n|on)\s*(minut|daqiqa|soat|kun)\s*(dan|da)?\s*(keyin|so'ng|song)\b"), ' ')
        .replaceAll(RegExp(r"\b([\d]+|bir|ikki|uch|to'rt|tort|besh|olti|yetti|sakkiz|to'qqiz|toqqiz|o'n|on)\s*(minut|daqiqa|soat|kun)\s*oldin\b"), ' ')
        .replaceAll(RegExp(r"\b(?:soat\s*)?\d{1,2}(?:[:.]\d{2})?\s*da\b|\bsoat\s*\d{1,2}(?:[:.]\d{2})?\b"), ' ')
        .replaceAll(RegExp(r"\bo'nda\b|\bonda\b|\bto'qqizda\b|\btoqqizda\b|\bsakkizda\b|\byettida\b|\boltida\b|\bbeshda\b|\bto'rtda\b|\btortda\b|\buchda\b|\bikkida\b|\bbirda\b"), ' ')
        .replaceAll(RegExp(r"\byarimda\b"), ' ');

    var title = withoutSchedule
        .replaceAll(RegExp(r"\b(eslatib qo'y|eslatib qoy|eslat|qo'y|qoy)\b"), ' ')
        .replaceAll(RegExp(r"\b(menga|meni|mening|iltimos|kerak|bo'ladi|bo'lishi|kerakmi|bor)\b"), ' ')
        .replaceAll(RegExp(r"\b(shuni|buni)\b"), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (title.contains('suv') && title.contains('ich')) return 'Suv ichish';
    if (title.contains('dori') && title.contains('ich')) return 'Dori ichish';
    if (title.contains("qo'ng'iroq")) {
      if (title.contains('ukamga')) return "Ukamga qo'ng'iroq";
      if (title.contains('onamga')) return "Onamga qo'ng'iroq";
      return "Qo'ng'iroq qilish";
    }
    if (title.contains('uchrashuv')) return 'Uchrashuv';
    if (title.contains("yig'ilish") || title.contains('yigilish')) {
      return "Yig'ilish";
    }
    if (title.contains('doktor') || title.contains('shifokor')) {
      return 'Doktorga borish';
    }

    return _normalizer.cleanupTitle(title);
  }

  String _detectCategory(String title, String text) {
    final source = '$title $text';
    final healthKeywords = ['dori', 'suv', 'sport', 'doktor', 'shifokor', 'vitamin'];
    final workKeywords = ['uchrashuv', "yig'ilish", 'deadline', 'ish', "qo'ng'iroq", 'mijoz'];

    if (healthKeywords.any(source.contains)) {
      return AppConstants.categoryHealth;
    }
    if (workKeywords.any(source.contains)) {
      return AppConstants.categoryWork;
    }
    return AppConstants.categoryPersonal;
  }

  int _applyDayPart(int hour, String text) {
    if ((text.contains('kechki') || text.contains('kechqurun')) && hour < 12) {
      return hour + 12;
    }
    if (text.contains('tush') && hour < 12) {
      return hour == 12 ? 12 : hour + 12;
    }
    return hour;
  }

  int _dayOffset(DateTime reference, DateTime scheduledAt) {
    final referenceDate =
        DateTime(reference.year, reference.month, reference.day);
    final scheduledDate =
        DateTime(scheduledAt.year, scheduledAt.month, scheduledAt.day);
    return scheduledDate.difference(referenceDate).inDays;
  }

  int? _parseNumber(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final trimmed = raw.trim();
    return int.tryParse(trimmed) ?? _wordNumbers[trimmed];
  }
}
