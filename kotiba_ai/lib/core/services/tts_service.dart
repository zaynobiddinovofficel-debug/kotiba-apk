import 'dart:io';
import 'package:dio/dio.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class TtsService {
  final _dio = Dio();
  final _player = AudioPlayer();

  Future<void> speak(String text) async {
    final prefs = await SharedPreferences.getInstance();
    final iamToken = prefs.getString(AppConstants.yandexIamToken) ?? '';
    final folderId = prefs.getString(AppConstants.yandexFolderId) ?? '';

    if (iamToken.isEmpty || folderId.isEmpty) {
      throw Exception('Yandex credentials not configured');
    }

    try {
      final response = await _dio.post(
        AppConstants.yandexTtsUrl,
        data: {
          'text': text,
          'lang': 'uz-UZ',
          'format': 'oggopus',
          'folderId': folderId,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $iamToken',
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          responseType: ResponseType.bytes,
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 15),
        ),
      );

      if (response.statusCode == 200) {
        final bytes = response.data as List<int>;
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/tts_output.ogg');
        await file.writeAsBytes(bytes);
        await _player.setFilePath(file.path);
        await _player.play();
      } else {
        throw Exception('TTS failed: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('TTS network error: ${e.message}');
    }
  }

  Future<void> dispose() async {
    await _player.dispose();
  }
}
