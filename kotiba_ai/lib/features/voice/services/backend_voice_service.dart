import 'dart:convert';
import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_payload_reader.dart';

class BackendVoiceService {
  BackendVoiceService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<Map<String, dynamic>> speak(String text) async {
    final response = await _apiClient.raw.post(
      '/voice/speak',
      data: {'text': text},
    );

    final payload = ApiPayloadReader.pickMap(
      response.data,
      keys: const ['data', 'result'],
    );

    final audioBase64 = (payload['audioBase64'] ?? '').toString().trim();
    if (audioBase64.isEmpty) {
      throw Exception('Ovoz ma\'lumoti qaytmadi');
    }

    return {
      'bytes': base64Decode(audioBase64),
      'mimeType': (payload['mimeType'] ?? 'audio/wav').toString().trim(),
    };
  }

  Future<Map<String, dynamic>> sendVoiceCommand(FormData formData) async {
    final response = await _apiClient.raw.post(
      '/voice',
      data: formData,
      options: Options(headers: {'Content-Type': 'multipart/form-data'}),
    );
    return ApiPayloadReader.pickMap(
      response.data,
      keys: const ['data', 'result'],
    );
  }
}
