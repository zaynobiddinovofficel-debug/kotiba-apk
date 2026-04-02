import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/daily_digest_service.dart';
import '../../dashboard/provider/dashboard_provider.dart';
import '../models/journal_entry.dart';
import '../services/notes_service.dart';

final notesServiceProvider = Provider<NotesService>((ref) {
  return NotesService();
});

final journalEntriesProvider = FutureProvider<List<JournalEntry>>((ref) async {
  final payload = await ref.read(notesServiceProvider).getNotes();
  return payload.map(JournalEntry.fromJson).toList();
});

Future<void> refreshJournal(WidgetRef ref) async {
  ref.invalidate(journalEntriesProvider);
  ref.invalidate(dashboardSummaryProvider);
  await Future.wait([
    ref.read(journalEntriesProvider.future),
    ref.read(dashboardSummaryProvider.future),
  ]);
  unawaited(ref.read(dailyDigestServiceProvider).refreshAndScheduleDigests());
}
