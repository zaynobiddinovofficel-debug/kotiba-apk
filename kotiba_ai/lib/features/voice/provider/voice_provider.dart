import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../../core/services/stt_service.dart';
import '../../../core/services/ai_service.dart';

part 'voice_provider.g.dart';

enum VoiceStatus { idle, recording, processing, done, error }

class VoiceState {
  final VoiceStatus status;
  final String transcript;
  final AiSuggestion? suggestion;
  final String? error;

  const VoiceState({
    this.status = VoiceStatus.idle,
    this.transcript = '',
    this.suggestion,
    this.error,
  });

  VoiceState copyWith({
    VoiceStatus? status,
    String? transcript,
    AiSuggestion? suggestion,
    String? error,
  }) {
    return VoiceState(
      status: status ?? this.status,
      transcript: transcript ?? this.transcript,
      suggestion: suggestion ?? this.suggestion,
      error: error ?? this.error,
    );
  }
}

@riverpod
class VoiceNotifier extends _$VoiceNotifier {
  AudioRecorder? _recorder;

  @override
  VoiceState build() {
    _recorder = AudioRecorder();
    ref.onDispose(() {
      _recorder?.dispose();
    });
    return const VoiceState();
  }

  Future<void> startRecording() async {
    try {
      final hasPermission = await _recorder!.hasPermission();
      if (!hasPermission) {
        state = state.copyWith(
          status: VoiceStatus.error,
          error: 'Mikrofon ruxsati berilmagan',
        );
        return;
      }

      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/voice_input.wav';

      await _recorder!.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          bitRate: 128000,
          sampleRate: 16000,
        ),
        path: path,
      );

      state = state.copyWith(status: VoiceStatus.recording, error: null);
    } catch (e) {
      state = state.copyWith(
        status: VoiceStatus.error,
        error: 'Yozib olishni boshlashda xato: $e',
      );
    }
  }

  Future<void> stopAndProcess() async {
    try {
      final filePath = await _recorder!.stop();
      state = state.copyWith(status: VoiceStatus.processing);

      if (filePath == null) {
        state = state.copyWith(
          status: VoiceStatus.error,
          error: 'Fayl topilmadi',
        );
        return;
      }

      // Check internet
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity == ConnectivityResult.none) {
        state = state.copyWith(
          status: VoiceStatus.error,
          error: 'Internet ulanishi yo\'q',
        );
        return;
      }

      final sttService = SttService();
      final transcript = await sttService.transcribe(filePath);

      state = state.copyWith(transcript: transcript);

      // Get AI suggestion
      final aiService = AiService();
      final suggestion = await aiService.parseReminder(transcript);

      state = state.copyWith(
        status: VoiceStatus.done,
        suggestion: suggestion,
      );
    } catch (e) {
      state = state.copyWith(
        status: VoiceStatus.error,
        error: e.toString(),
      );
    }
  }

  Future<void> cancelRecording() async {
    try {
      await _recorder?.stop();
    } catch (_) {}
    state = const VoiceState();
  }

  void reset() {
    state = const VoiceState();
  }
}
