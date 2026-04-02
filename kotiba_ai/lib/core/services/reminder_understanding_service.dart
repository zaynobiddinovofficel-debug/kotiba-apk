import 'dart:math';

import '../constants/app_constants.dart';
import 'ai_service.dart';
import 'reminder_rule_parser.dart';
import 'reminder_text_normalizer.dart';

class ReminderUnderstandingService {
  ReminderUnderstandingService({
    AiService? aiService,
    ReminderRuleParser? ruleParser,
    ReminderTextNormalizer? normalizer,
  })  : _aiService = aiService ?? AiService(),
        _ruleParser = ruleParser ?? ReminderRuleParser(),
        _normalizer = normalizer ?? ReminderTextNormalizer();

  final AiService _aiService;
  final ReminderRuleParser _ruleParser;
  final ReminderTextNormalizer _normalizer;

  Future<AiSuggestion> parseReminder(String rawText) async {
    final normalized = _normalizer.normalize(rawText);
    final ruleSuggestion = _ruleParser.parse(normalized);

    if (_isStrongRuleSuggestion(ruleSuggestion)) {
      return ruleSuggestion!.copyWith(
        normalizedText: normalized,
        source: 'rules',
      );
    }

    try {
      final aiSuggestion = await _aiService.parseReminder(normalized);
      if (ruleSuggestion == null) {
        return aiSuggestion.copyWith(
          normalizedText: normalized,
          source: 'ai',
        );
      }

      return _merge(ruleSuggestion, aiSuggestion, normalized);
    } catch (_) {
      if (ruleSuggestion != null) {
        return ruleSuggestion.copyWith(
          normalizedText: normalized,
          source: 'rules',
        );
      }
      rethrow;
    }
  }

  bool _isStrongRuleSuggestion(AiSuggestion? suggestion) {
    if (suggestion == null) {
      return false;
    }
    final hasConcreteTitle =
        suggestion.title.trim().isNotEmpty && suggestion.title != 'Eslatma';
    final hasConcreteTime =
        suggestion.suggestedHour != AppConstants.defaultReminderHour ||
            suggestion.suggestedMinute !=
                AppConstants.defaultReminderMinute ||
            suggestion.suggestedDayOffset != 0;
    return hasConcreteTitle && hasConcreteTime;
  }

  AiSuggestion _merge(
    AiSuggestion rule,
    AiSuggestion ai,
    String normalized,
  ) {
    final mergedTitle = _preferRuleTitle(rule.title, ai.title);
    final mergedCategory = rule.category.isNotEmpty ? rule.category : ai.category;
    final mergedDayOffset =
        rule.suggestedDayOffset != 0 ? rule.suggestedDayOffset : ai.suggestedDayOffset;

    return ai.copyWith(
      title: mergedTitle,
      category: mergedCategory,
      suggestedHour: rule.suggestedHour,
      suggestedMinute: rule.suggestedMinute,
      suggestedDayOffset: mergedDayOffset,
      note: rule.note ?? ai.note,
      remindBeforeMinutes: rule.remindBeforeMinutes != 0
          ? rule.remindBeforeMinutes
          : ai.remindBeforeMinutes,
      isRepeating: rule.isRepeating || ai.isRepeating,
      repeatType: rule.repeatType ?? ai.repeatType,
      normalizedText: normalized,
      source: 'hybrid',
      confidence: max(rule.confidence, ai.confidence),
    );
  }

  String _preferRuleTitle(String ruleTitle, String aiTitle) {
    if (ruleTitle.trim().isEmpty || ruleTitle == 'Eslatma') {
      return aiTitle;
    }
    return ruleTitle;
  }
}
