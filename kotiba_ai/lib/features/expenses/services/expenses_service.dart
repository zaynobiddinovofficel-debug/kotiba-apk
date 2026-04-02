import '../../../core/network/api_client.dart';
import '../../../core/network/api_payload_reader.dart';

class ExpensesService {
  ExpensesService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<List<Map<String, dynamic>>> getExpenses() async {
    final response = await _apiClient.raw.get('/expenses');
    return ApiPayloadReader.pickList(
      response.data,
      keys: const ['data', 'expenses'],
    );
  }

  Future<Map<String, dynamic>> createExpense(
    Map<String, dynamic> payload,
  ) async {
    final response = await _apiClient.raw.post('/expenses', data: payload);
    return ApiPayloadReader.pickMap(
      response.data,
      keys: const ['data', 'expense'],
    );
  }

  Future<Map<String, dynamic>> updateExpense(
    String expenseId,
    Map<String, dynamic> payload,
  ) async {
    final response = await _apiClient.raw.patch(
      '/expenses/$expenseId',
      data: payload,
    );
    return ApiPayloadReader.pickMap(
      response.data,
      keys: const ['data', 'expense'],
    );
  }

  Future<void> deleteExpense(String expenseId) async {
    await _apiClient.raw.delete('/expenses/$expenseId');
  }

  Future<Map<String, dynamic>> updateFinanceProfile({
    required num monthlyIncome,
    required num monthlyLimit,
  }) async {
    final response = await _apiClient.raw.patch(
      '/auth/profile',
      data: {
        'finance': {
          'monthlyIncome': monthlyIncome,
          'monthlyLimit': monthlyLimit,
        },
      },
    );

    return ApiPayloadReader.pickMap(
      response.data,
      keys: const ['data', 'user'],
    );
  }
}
