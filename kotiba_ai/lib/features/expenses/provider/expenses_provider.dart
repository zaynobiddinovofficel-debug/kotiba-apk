import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/daily_digest_service.dart';
import '../../dashboard/provider/dashboard_provider.dart';
import '../models/expense_entry.dart';
import '../services/expenses_service.dart';

final expensesServiceProvider = Provider<ExpensesService>((ref) {
  return ExpensesService();
});

final expensesListProvider = FutureProvider<List<ExpenseEntry>>((ref) async {
  final payload = await ref.read(expensesServiceProvider).getExpenses();
  return payload.map(ExpenseEntry.fromJson).toList();
});

Future<void> refreshExpenses(WidgetRef ref) async {
  ref.invalidate(expensesListProvider);
  ref.invalidate(dashboardSummaryProvider);
  await Future.wait([
    ref.read(expensesListProvider.future),
    ref.read(dashboardSummaryProvider.future),
  ]);
  unawaited(ref.read(dailyDigestServiceProvider).refreshAndScheduleDigests());
}
