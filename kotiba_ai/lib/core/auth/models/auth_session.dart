class AuthSession {
  const AuthSession({
    required this.token,
    this.refreshToken,
    this.name,
    this.email,
  });

  final String token;
  final String? refreshToken;
  final String? name;
  final String? email;

  bool get isAuthenticated => token.isNotEmpty;

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'refreshToken': refreshToken,
      'name': name,
      'email': email,
    };
  }

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      token: (json['token'] ?? json['accessToken'] ?? '').toString(),
      refreshToken: (json['refreshToken'] ?? '').toString().isEmpty
          ? null
          : (json['refreshToken']).toString(),
      name: _pickString(json, const ['name', 'fullName']),
      email: _pickString(json, const ['email']),
    );
  }

  static String? _pickString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }
}
