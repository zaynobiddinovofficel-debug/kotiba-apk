import '../../../core/network/api_client.dart';
import '../../../core/network/api_payload_reader.dart';

class NotesService {
  NotesService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<List<Map<String, dynamic>>> getNotes() async {
    final response = await _apiClient.raw.get('/notes');
    return ApiPayloadReader.pickList(
      response.data,
      keys: const ['data', 'notes'],
    );
  }

  Future<Map<String, dynamic>> createNote(Map<String, dynamic> payload) async {
    final response = await _apiClient.raw.post('/notes', data: payload);
    return ApiPayloadReader.pickMap(
      response.data,
      keys: const ['data', 'note'],
    );
  }

  Future<Map<String, dynamic>> updateNote(
    String noteId,
    Map<String, dynamic> payload,
  ) async {
    final response = await _apiClient.raw.patch('/notes/$noteId', data: payload);
    return ApiPayloadReader.pickMap(
      response.data,
      keys: const ['data', 'note'],
    );
  }

  Future<void> deleteNote(String noteId) async {
    await _apiClient.raw.delete('/notes/$noteId');
  }
}
