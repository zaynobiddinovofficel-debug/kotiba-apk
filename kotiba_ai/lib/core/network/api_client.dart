import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import 'session_storage.dart';

class ApiClient {
  ApiClient({SessionStorage? sessionStorage})
      : _sessionStorage = sessionStorage ?? SessionStorage() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.backendBaseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final session = await _sessionStorage.readSession();
          if (session?.token.isNotEmpty == true) {
            options.headers['Authorization'] = 'Bearer ${session!.token}';
          }
          handler.next(options);
        },
      ),
    );
  }

  final SessionStorage _sessionStorage;
  late final Dio _dio;

  Dio get raw => _dio;
}
