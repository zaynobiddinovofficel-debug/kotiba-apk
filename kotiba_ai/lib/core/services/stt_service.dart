import 'dart:io';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class SttService {
  final _dio = Dio();

  Future<String> transcribe(String filePath) async {
    final prefs = await SharedPreferences.getInstance();
    final apiKey = prefs.getString(AppConstants.uzbekvoiceApiKey) ?? '';
    if (apiKey.isEmpty) throw Exception('UzbeVoice API key not configured');

    final file = File(filePath);
    if (!await file.exists()) throw Exception('Audio file not found');

    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: 'audio.wav'),
    });

    try {
      final response = await _dio.post(
        AppConstants.uzbekVoiceSttUrl,
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $apiKey',
          },
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map && data.containsKey('text')) {
          return data['text'] as String;
        }
        throw Exception('Unexpected response format');
      }
      throw Exception('STT failed: ${response.statusCode}');
    } on DioException catch (e) {
      throw Exception('STT network error: ${e.message}');
    }
  }
}
