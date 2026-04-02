class ApiPayloadReader {
  static Map<String, dynamic> asMap(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    return {};
  }

  static Map<String, dynamic> pickMap(dynamic raw, {List<String> keys = const ['data']}) {
    final map = asMap(raw);
    for (final key in keys) {
      final value = map[key];
      if (value is Map<String, dynamic>) {
        return value;
      }
      if (value is Map) {
        return Map<String, dynamic>.from(value);
      }
    }
    return map;
  }

  static List<Map<String, dynamic>> pickList(
    dynamic raw, {
    List<String> keys = const ['data', 'tasks', 'notes', 'expenses'],
  }) {
    if (raw is List) {
      return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }

    final map = asMap(raw);
    for (final key in keys) {
      final value = map[key];
      if (value is List) {
        return value
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    }
    return const [];
  }
}
