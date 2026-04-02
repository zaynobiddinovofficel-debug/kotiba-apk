import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'assistant_command_service.dart';
import '../../../core/services/ai_service.dart';
import 'backend_voice_service.dart';

class VoiceFlowResult {
  const VoiceFlowResult({
    required this.transcript,
    required this.assistantReply,
    required this.intent,
    this.suggestion,
  });

  final String transcript;
  final String assistantReply;
  final String intent;
  final AiSuggestion? suggestion;
}

class VoiceFlowService {
  VoiceFlowService({
    AssistantCommandService? assistantCommandService,
    BackendVoiceService? backendVoiceService,
    Connectivity? connectivity,
  })  : _assistantCommandService =
            assistantCommandService ?? AssistantCommandService(),
        _backendVoiceService = backendVoiceService ?? BackendVoiceService(),
        _connectivity = connectivity ?? Connectivity();

  final AssistantCommandService _assistantCommandService;
  final BackendVoiceService _backendVoiceService;
  final Connectivity _connectivity;

  Future<VoiceFlowResult> processRecording(String filePath) async {
    final connectivity = await _connectivity.checkConnectivity();
    if (connectivity.contains(ConnectivityResult.none)) {
      throw Exception('Internet ulanishi yo\'q');
    }

    final formData = FormData.fromMap({
      'audio': await MultipartFile.fromFile(
        filePath,
        filename: 'voice_input.wav',
      ),
    });

    final payload = await _backendVoiceService.sendVoiceCommand(formData);
    if (payload['noSpeech'] == true) {
      throw Exception('Ovoz aniqlanmadi');
    }

    final backendResult = _assistantCommandService.fromPayload(
      payload,
      fallbackText: (payload['userText'] ?? '').toString(),
    );

    return VoiceFlowResult(
      transcript: (payload['userText'] ?? '').toString().trim(),
      assistantReply: backendResult.assistantReply,
      intent: backendResult.intent,
      suggestion: backendResult.suggestion,
    );
  }
}
