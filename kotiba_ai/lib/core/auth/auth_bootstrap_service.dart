import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'auth_service.dart';
import 'dev_auth_credentials.dart';
import 'models/auth_session.dart';

enum AuthBootstrapStatus {
  authenticated,
  skipped,
  failed,
}

class AuthBootstrapResult {
  const AuthBootstrapResult({
    required this.status,
    this.session,
    this.message,
  });

  final AuthBootstrapStatus status;
  final AuthSession? session;
  final String? message;
}

class AuthBootstrapService {
  AuthBootstrapService({AuthService? authService})
      : _authService = authService ?? AuthService();

  final AuthService _authService;

  Future<AuthBootstrapResult> ensureSession({
    bool allowDevFallback = false,
  }) async {
    final existingSession = await _authService.currentSession();
    if (existingSession?.isAuthenticated == true) {
      final validation = await _validateExistingSession(existingSession!);
      if (validation != null) {
        return validation;
      }
    }

    if (!allowDevFallback || !DevAuthCredentials.current.isConfigured) {
      return const AuthBootstrapResult(
        status: AuthBootstrapStatus.skipped,
        message: 'Local auth credentials topilmadi',
      );
    }

    try {
      final session = await _authService.login(
        email: DevAuthCredentials.current.email,
        password: DevAuthCredentials.current.password,
      );

      return AuthBootstrapResult(
        status: AuthBootstrapStatus.authenticated,
        session: session,
      );
    } on DioException catch (error) {
      final message = error.response?.data is Map<String, dynamic>
          ? (error.response?.data['message']?.toString())
          : error.message;
      debugPrint('Auth bootstrap login failed: $message');
      return AuthBootstrapResult(
        status: AuthBootstrapStatus.failed,
        message: message ?? 'Login ishlamadi',
      );
    } catch (error) {
      debugPrint('Auth bootstrap unexpected error: $error');
      return AuthBootstrapResult(
        status: AuthBootstrapStatus.failed,
        message: error.toString(),
      );
    }
  }

  Future<AuthBootstrapResult?> _validateExistingSession(
    AuthSession session,
  ) async {
    try {
      await _authService.getMe();
      return AuthBootstrapResult(
        status: AuthBootstrapStatus.authenticated,
        session: session,
      );
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) {
        await _authService.logout();
        return null;
      }

      debugPrint(
        'Auth bootstrap validation skipped because backend check failed: ${error.message}',
      );
      return AuthBootstrapResult(
        status: AuthBootstrapStatus.authenticated,
        session: session,
      );
    } catch (error) {
      debugPrint(
        'Auth bootstrap validation unexpected error: $error',
      );
      return AuthBootstrapResult(
        status: AuthBootstrapStatus.authenticated,
        session: session,
      );
    }
  }
}
