import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';

class ReminderTaskLinkStore {
  Future<Map<String, int>> readLinks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.reminderTaskLinks);
    if (raw == null || raw.trim().isEmpty) {
      return {};
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return {};
      }

      return decoded.map<String, int>((key, value) {
        final intValue = value is int ? value : int.tryParse('$value') ?? -1;
        return MapEntry(key.toString(), intValue);
      })..removeWhere((_, value) => value < 0);
    } catch (_) {
      return {};
    }
  }

  Future<int?> getReminderId(String backendTaskId) async {
    final links = await readLinks();
    return links[backendTaskId];
  }

  Future<String?> getBackendTaskId(int reminderId) async {
    final links = await readLinks();
    for (final entry in links.entries) {
      if (entry.value == reminderId) {
        return entry.key;
      }
    }
    return null;
  }

  Future<void> saveLink({
    required String backendTaskId,
    required int reminderId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final links = await readLinks();
    links[backendTaskId] = reminderId;
    await prefs.setString(
      AppConstants.reminderTaskLinks,
      jsonEncode(links),
    );
  }

  Future<void> removeByBackendTaskId(String backendTaskId) async {
    final prefs = await SharedPreferences.getInstance();
    final links = await readLinks();
    links.remove(backendTaskId);
    await prefs.setString(
      AppConstants.reminderTaskLinks,
      jsonEncode(links),
    );
  }

  Future<void> removeByReminderId(int reminderId) async {
    final prefs = await SharedPreferences.getInstance();
    final links = await readLinks();
    final targetKey = links.entries
        .where((entry) => entry.value == reminderId)
        .map((entry) => entry.key)
        .cast<String?>()
        .firstWhere(
          (value) => value != null,
          orElse: () => null,
        );

    if (targetKey == null) {
      return;
    }

    links.remove(targetKey);
    await prefs.setString(
      AppConstants.reminderTaskLinks,
      jsonEncode(links),
    );
  }
}
