import 'package:dio/dio.dart';

import 'models/auth_session.dart';
import '../network/api_client.dart';
import '../network/session_storage.dart';

class AuthService {
  AuthService({
    ApiClient? apiClient,
    SessionStorage? sessionStorage,
  })  : _sessionStorage = sessionStorage ?? SessionStorage(),
        _apiClient = apiClient ?? ApiClient(sessionStorage: sessionStorage);

  final SessionStorage _sessionStorage;
  final ApiClient _apiClient;

  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.raw.post(
      '/auth/register',
      data: {
        'name': name,
        'email': email,
        'password': password,
      },
    );

    final session = _extractSession(response.data);
    await _sessionStorage.saveSession(session);
    return session;
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.raw.post(
      '/auth/login',
      data: {
        'email': email,
        'password': password,
      },
    );

    final session = _extractSession(response.data);
    await _sessionStorage.saveSession(session);
    return session;
  }

  Future<AuthSession?> currentSession() {
    return _sessionStorage.readSession();
  }

  Future<Map<String, dynamic>> getMe() async {
    final response = await _apiClient.raw.get('/auth/me');
    final data = _asMap(response.data);
    final payload = _normalizePayload(_pickPayload(data));
    final currentSession = await _sessionStorage.readSession();

    final session = AuthSession(
      token: currentSession?.token ?? '',
      refreshToken: currentSession?.refreshToken,
      name: _pickString(payload, const ['name']),
      email: _pickString(payload, const ['email']),
    );
    if (session.token.isNotEmpty) {
      await _sessionStorage.saveSession(session);
    }

    return payload;
  }

  Future<void> logout() {
    return _sessionStorage.clearSession();
  }

  AuthSession _extractSession(dynamic raw) {
    final data = _asMap(raw);
    final payload = _normalizePayload(_pickPayload(data));

    final token = _pickString(
      payload,
      const ['token', 'accessToken', 'jwt'],
    );

    if (token == null || token.isEmpty) {
      throw DioException(
        requestOptions: RequestOptions(path: '/auth'),
        error: 'Token topilmadi',
      );
    }

    return AuthSession(
      token: token,
      refreshToken: _pickString(payload, const ['refreshToken']),
      name: _pickString(payload, const ['name']),
      email: _pickString(payload, const ['email']),
    );
  }

  Map<String, dynamic> _pickPayload(Map<String, dynamic> data) {
    if (data['data'] is Map<String, dynamic>) {
      return Map<String, dynamic>.from(data['data'] as Map<String, dynamic>);
    }
    if (data['user'] is Map<String, dynamic>) {
      return Map<String, dynamic>.from(data['user'] as Map<String, dynamic>);
    }
    return data;
  }

  Map<String, dynamic> _normalizePayload(Map<String, dynamic> payload) {
    final normalized = Map<String, dynamic>.from(payload);

    if (payload['user'] is Map<String, dynamic>) {
      normalized.addAll(
        Map<String, dynamic>.from(payload['user'] as Map<String, dynamic>),
      );
    } else if (payload['user'] is Map) {
      normalized.addAll(
        Map<String, dynamic>.from(payload['user'] as Map),
      );
    }

    return normalized;
  }

  Map<String, dynamic> _asMap(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    return {};
  }

  String? _pickString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }
}
