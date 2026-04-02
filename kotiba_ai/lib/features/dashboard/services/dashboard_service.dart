import '../../../core/network/api_client.dart';
import '../../../core/network/api_payload_reader.dart';

class DashboardService {
  DashboardService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<Map<String, dynamic>> getSummary() async {
    final response = await _apiClient.raw.get('/dashboard/summary');
    return ApiPayloadReader.pickMap(
      response.data,
      keys: const ['data', 'summary'],
    );
  }
}
