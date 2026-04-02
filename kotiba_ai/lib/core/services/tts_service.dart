import 'dart:io';

import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

import '../../features/voice/services/backend_voice_service.dart';

class TtsService {
  TtsService({
    AudioPlayer? player,
    BackendVoiceService? backendVoiceService,
  })  : _player = player ?? AudioPlayer(),
        _backendVoiceService = backendVoiceService ?? BackendVoiceService();

  final AudioPlayer _player;
  final BackendVoiceService _backendVoiceService;

  Future<void> speak(String text) async {
    final payload = await _backendVoiceService.speak(text);
    final bytes = payload['bytes'];
    final mimeType = (payload['mimeType'] ?? 'audio/wav').toString();

    if (bytes is! List<int>) {
      throw Exception('Audio ma\'lumoti noto\'g\'ri qaytdi');
    }

    final extension = mimeType.contains('ogg')
        ? 'ogg'
        : mimeType.contains('mpeg')
            ? 'mp3'
            : 'wav';
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/tts_${DateTime.now().millisecondsSinceEpoch}.$extension',
    );
    await file.writeAsBytes(bytes);
    await _player.stop();
    await _player.setFilePath(file.path);
    await _player.play();
  }

  Future<void> dispose() async {
    await _player.dispose();
  }
}
