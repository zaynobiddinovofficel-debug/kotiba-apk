import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class AiSuggestion {
  final String title;
  final String category;
  final int suggestedHour;
  final int suggestedMinute;

  const AiSuggestion({
    required this.title,
    required this.category,
    required this.suggestedHour,
    required this.suggestedMinute,
  });

  factory AiSuggestion.fromJson(Map<String, dynamic> json) {
    return AiSuggestion(
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? AppConstants.categoryPersonal,
      suggestedHour: json['suggestedHour'] as int? ?? 18,
      suggestedMinute: json['suggestedMinute'] as int? ?? 0,
    );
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
    if (apiKey.isEmpty) throw Exception('Claude API key not configured');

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
    if (apiKey.isEmpty) throw Exception('OpenAI API key not configured');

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
    final provider = prefs.getString(AppConstants.aiProvider) ?? AppConstants.providerClaude;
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
