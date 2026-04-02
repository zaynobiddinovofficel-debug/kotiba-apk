import 'package:shared_preferences/shared_preferences.dart';

import '../auth/models/auth_session.dart';
import '../constants/app_constants.dart';

class SessionStorage {
  Future<AuthSession?> readSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.authToken) ?? '';
    if (token.isEmpty) {
      return null;
    }

    return AuthSession(
      token: token,
      refreshToken: prefs.getString(AppConstants.authRefreshToken),
      name: prefs.getString(AppConstants.authUserName),
      email: prefs.getString(AppConstants.authUserEmail),
    );
  }

  Future<void> saveSession(AuthSession session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.authToken, session.token);

    if (session.refreshToken?.isNotEmpty == true) {
      await prefs.setString(
        AppConstants.authRefreshToken,
        session.refreshToken!,
      );
    } else {
      await prefs.remove(AppConstants.authRefreshToken);
    }

    if (session.name?.isNotEmpty == true) {
      await prefs.setString(AppConstants.authUserName, session.name!);
    }
    if (session.email?.isNotEmpty == true) {
      await prefs.setString(AppConstants.authUserEmail, session.email!);
    }
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.authToken);
    await prefs.remove(AppConstants.authRefreshToken);
    await prefs.remove(AppConstants.authUserName);
    await prefs.remove(AppConstants.authUserEmail);
  }
}
