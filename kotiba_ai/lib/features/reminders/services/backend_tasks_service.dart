import '../../../core/network/api_client.dart';
import '../../../core/network/api_payload_reader.dart';

class BackendTasksService {
  BackendTasksService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<List<Map<String, dynamic>>> getTasks() async {
    final response = await _apiClient.raw.get('/tasks');
    return ApiPayloadReader.pickList(
      response.data,
      keys: const ['data', 'tasks'],
    );
  }

  Future<Map<String, dynamic>> createTask(Map<String, dynamic> payload) async {
    final response = await _apiClient.raw.post('/tasks', data: payload);
    return ApiPayloadReader.pickMap(
      response.data,
      keys: const ['data', 'task'],
    );
  }

  Future<Map<String, dynamic>> updateTask(
    String taskId,
    Map<String, dynamic> payload,
  ) async {
    final response = await _apiClient.raw.patch('/tasks/$taskId', data: payload);
    return ApiPayloadReader.pickMap(
      response.data,
      keys: const ['data', 'task'],
    );
  }

  Future<void> deleteTask(String taskId) async {
    await _apiClient.raw.delete('/tasks/$taskId');
  }
}
