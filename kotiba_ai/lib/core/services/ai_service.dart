import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

class AiSuggestion {
  final String title;
  final String category;
  final int suggestedHour;
  final int suggestedMinute;
  final int suggestedDayOffset;
  final String? note;
  final int remindBeforeMinutes;
  final bool isRepeating;
  final String? repeatType;
  final String normalizedText;
  final String source;
  final double confidence;
  final String? backendTaskId;
  final String? backendNoteId;
  final String? intent;
  final String? assistantReply;
  final String? noteBody;
  final String entityType;
  final bool persistedRemotely;

  const AiSuggestion({
    required this.title,
    required this.category,
    required this.suggestedHour,
    required this.suggestedMinute,
    this.suggestedDayOffset = 0,
    this.note,
    this.remindBeforeMinutes = 0,
    this.isRepeating = false,
    this.repeatType,
    this.normalizedText = '',
    this.source = 'ai',
    this.confidence = 0,
    this.backendTaskId,
    this.backendNoteId,
    this.intent,
    this.assistantReply,
    this.noteBody,
    this.entityType = 'task',
    this.persistedRemotely = false,
  });

  factory AiSuggestion.fromJson(Map<String, dynamic> json) {
    return AiSuggestion(
      title: _asString(json['title']),
      category: _asString(
        json['category'],
        fallback: AppConstants.categoryPersonal,
      ),
      suggestedHour: _asInt(
        json['suggestedHour'],
        fallback: AppConstants.defaultReminderHour,
      ),
      suggestedMinute: _asInt(
        json['suggestedMinute'],
        fallback: AppConstants.defaultReminderMinute,
      ),
      suggestedDayOffset: _asInt(json['suggestedDayOffset']),
      note: _asNullableString(json['note']),
      remindBeforeMinutes: _asInt(json['remindBeforeMinutes']),
      isRepeating: _asBool(json['isRepeating']),
      repeatType: _asNullableString(json['repeatType']),
      normalizedText: _asString(json['normalizedText']),
      source: _asString(json['source'], fallback: 'ai'),
      confidence: _asDouble(json['confidence']),
      backendTaskId: _asNullableString(json['backendTaskId']),
      backendNoteId: _asNullableString(json['backendNoteId']),
      intent: _asNullableString(json['intent']),
      assistantReply: _asNullableString(json['assistantReply']),
      noteBody: _asNullableString(json['noteBody']),
      entityType: _asString(json['entityType'], fallback: 'task'),
      persistedRemotely: _asBool(json['persistedRemotely']),
    );
  }

  AiSuggestion copyWith({
    String? title,
    String? category,
    int? suggestedHour,
    int? suggestedMinute,
    int? suggestedDayOffset,
    String? note,
    int? remindBeforeMinutes,
    bool? isRepeating,
    String? repeatType,
    String? normalizedText,
    String? source,
    double? confidence,
    String? backendTaskId,
    String? backendNoteId,
    String? intent,
    String? assistantReply,
    String? noteBody,
    String? entityType,
    bool? persistedRemotely,
  }) {
    return AiSuggestion(
      title: title ?? this.title,
      category: category ?? this.category,
      suggestedHour: suggestedHour ?? this.suggestedHour,
      suggestedMinute: suggestedMinute ?? this.suggestedMinute,
      suggestedDayOffset: suggestedDayOffset ?? this.suggestedDayOffset,
      note: note ?? this.note,
      remindBeforeMinutes: remindBeforeMinutes ?? this.remindBeforeMinutes,
      isRepeating: isRepeating ?? this.isRepeating,
      repeatType: repeatType ?? this.repeatType,
      normalizedText: normalizedText ?? this.normalizedText,
      source: source ?? this.source,
      confidence: confidence ?? this.confidence,
      backendTaskId: backendTaskId ?? this.backendTaskId,
      backendNoteId: backendNoteId ?? this.backendNoteId,
      intent: intent ?? this.intent,
      assistantReply: assistantReply ?? this.assistantReply,
      noteBody: noteBody ?? this.noteBody,
      entityType: entityType ?? this.entityType,
      persistedRemotely: persistedRemotely ?? this.persistedRemotely,
    );
  }

  static String _asString(dynamic value, {String fallback = ''}) {
    if (value is String) {
      return value.trim();
    }
    return fallback;
  }

  static String? _asNullableString(dynamic value) {
    final parsed = _asString(value);
    return parsed.isEmpty ? null : parsed;
  }

  static int _asInt(dynamic value, {int fallback = 0}) {
    if (value is int) {
      return value;
    }
    if (value is double) {
      return value.round();
    }
    if (value is String) {
      return int.tryParse(value) ?? fallback;
    }
    return fallback;
  }

  static bool _asBool(dynamic value) {
    if (value is bool) {
      return value;
    }
    if (value is String) {
      return value.toLowerCase() == 'true';
    }
    return false;
  }

  static double _asDouble(dynamic value) {
    if (value is double) {
      return value;
    }
    if (value is int) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value) ?? 0;
    }
    return 0;
  }
}

abstract class AiProvider {
  Future<AiSuggestion> parseReminder(String text);
}

class ClaudeAiProvider implements AiProvider {
  final _dio = Dio();

  @override
  Future<AiSuggestion> parseReminder(String text) async {
    final prefs = await SharedPreferences.getInstance();
    final apiKey = prefs.getString(AppConstants.claudeApiKey) ?? '';
    if (apiKey.isEmpty) {
      throw Exception('Claude API key not configured');
    }

    final prompt = AppConstants.aiPromptTemplate.replaceFirst('{text}', text);

    try {
      final response = await _dio.post(
        AppConstants.claudeApiUrl,
        data: jsonEncode({
          'model': AppConstants.claudeModel,
          'max_tokens': 256,
          'messages': [
            {'role': 'user', 'content': prompt}
          ],
        }),
        options: Options(
          headers: {
            'x-api-key': apiKey,
            'anthropic-version': '2023-06-01',
            'Content-Type': 'application/json',
          },
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200) {
        final content = response.data['content'] as List;
        final rawText = content.first['text'] as String;
        return _parseJson(rawText);
      }
      throw Exception('Claude API error: ${response.statusCode}');
    } on DioException catch (e) {
      throw Exception('Claude network error: ${e.message}');
    }
  }

  AiSuggestion _parseJson(String raw) {
    final cleaned = raw.trim();
    final startIdx = cleaned.indexOf('{');
    final endIdx = cleaned.lastIndexOf('}');
    if (startIdx == -1 || endIdx == -1) {
      throw Exception('Invalid JSON from AI: $raw');
    }
    final jsonStr = cleaned.substring(startIdx, endIdx + 1);
    return AiSuggestion.fromJson(jsonDecode(jsonStr) as Map<String, dynamic>);
  }
}

class OpenAiProvider implements AiProvider {
  final _dio = Dio();

  @override
  Future<AiSuggestion> parseReminder(String text) async {
    final prefs = await SharedPreferences.getInstance();
    final apiKey = prefs.getString(AppConstants.openaiApiKey) ?? '';
    if (apiKey.isEmpty) {
      throw Exception('OpenAI API key not configured');
    }

    final prompt = AppConstants.aiPromptTemplate.replaceFirst('{text}', text);

    try {
      final response = await _dio.post(
        AppConstants.openaiApiUrl,
        data: jsonEncode({
          'model': AppConstants.openaiModel,
          'max_tokens': 256,
          'messages': [
            {'role': 'user', 'content': prompt}
          ],
        }),
        options: Options(
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200) {
        final choices = response.data['choices'] as List;
        final rawText = choices.first['message']['content'] as String;
        return _parseJson(rawText);
      }
      throw Exception('OpenAI API error: ${response.statusCode}');
    } on DioException catch (e) {
      throw Exception('OpenAI network error: ${e.message}');
    }
  }

  AiSuggestion _parseJson(String raw) {
    final cleaned = raw.trim();
    final startIdx = cleaned.indexOf('{');
    final endIdx = cleaned.lastIndexOf('}');
    if (startIdx == -1 || endIdx == -1) {
      throw Exception('Invalid JSON from AI: $raw');
    }
    final jsonStr = cleaned.substring(startIdx, endIdx + 1);
    return AiSuggestion.fromJson(jsonDecode(jsonStr) as Map<String, dynamic>);
  }
}

class AiService {
  Future<AiProvider> _getProvider() async {
    final prefs = await SharedPreferences.getInstance();
    final provider =
        prefs.getString(AppConstants.aiProvider) ?? AppConstants.providerClaude;
    if (provider == AppConstants.providerOpenAI) {
      return OpenAiProvider();
    }
    return ClaudeAiProvider();
  }

  Future<AiSuggestion> parseReminder(String text) async {
    final provider = await _getProvider();
    return provider.parseReminder(text);
  }
}
