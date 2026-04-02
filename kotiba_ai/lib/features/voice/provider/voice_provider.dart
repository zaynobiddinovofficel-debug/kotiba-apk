import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import '../../../core/services/ai_service.dart';
import '../services/voice_flow_service.dart';

part 'voice_provider.g.dart';

enum VoiceStatus { idle, recording, processing, done, error }

class VoiceState {
  final VoiceStatus status;
  final String transcript;
  final AiSuggestion? suggestion;
  final String assistantReply;
  final String? error;

  const VoiceState({
    this.status = VoiceStatus.idle,
    this.transcript = '',
    this.suggestion,
    this.assistantReply = '',
    this.error,
  });

  VoiceState copyWith({
    VoiceStatus? status,
    String? transcript,
    AiSuggestion? suggestion,
    String? assistantReply,
    String? error,
  }) {
    return VoiceState(
      status: status ?? this.status,
      transcript: transcript ?? this.transcript,
      suggestion: suggestion ?? this.suggestion,
      assistantReply: assistantReply ?? this.assistantReply,
      error: error ?? this.error,
    );
  }
}

@riverpod
class VoiceNotifier extends _$VoiceNotifier {
  AudioRecorder? _recorder;
  late final VoiceFlowService _voiceFlowService;

  @override
  VoiceState build() {
    _recorder = AudioRecorder();
    _voiceFlowService = VoiceFlowService();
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

      final result = await _voiceFlowService.processRecording(filePath);

      state = state.copyWith(
        transcript: result.transcript,
        status: VoiceStatus.done,
        suggestion: result.suggestion,
        assistantReply: result.assistantReply,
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
