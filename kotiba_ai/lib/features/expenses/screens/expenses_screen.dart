import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../dashboard/models/dashboard_summary.dart';
import '../../dashboard/provider/dashboard_provider.dart';
import '../models/expense_entry.dart';
import '../provider/expenses_provider.dart';

class ExpensesScreen extends ConsumerWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(expensesListProvider);
    final dashboardAsync = ref.watch(dashboardSummaryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Xarajatlarim')),
      body: RefreshIndicator(
        onRefresh: () => refreshExpenses(ref),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            dashboardAsync.when(
              loading: () => const _LoadingCard(
                text: 'Xarajatlar summary tayyorlanmoqda...',
              ),
              error: (_, __) => const _ErrorCard(
                text: 'Xarajatlar summary yuklanmadi.',
              ),
              data: (summary) => _FinanceSummaryCard(summary: summary),
            ),
            const SizedBox(height: 12),
            dashboardAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
              data: (summary) => _FinanceProfileCard(summary: summary),
            ),
            const SizedBox(height: 16),
            const Text(
              'So\'nggi xarajatlar',
              style: TextStyle(
                color: AppColors.warmText,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            expensesAsync.when(
              loading: () => const _LoadingCard(
                text: 'Xarajatlar yuklanmoqda...',
              ),
              error: (error, _) => _ErrorCard(
                text: 'Xarajatlar yuklanmadi: $error',
              ),
              data: (expenses) {
                if (expenses.isEmpty) {
                  return const _EmptyExpensesCard();
                }
                return Column(
                  children: expenses
                      .map((expense) => _ExpenseTile(expense: expense))
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showExpenseEditorSheet(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Xarajat qo\'shish'),
      ),
    );
  }
}

class _FinanceSummaryCard extends StatelessWidget {
  const _FinanceSummaryCard({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final finance = summary.financeSummary;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.warmBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Xarajatlarim',
            style: TextStyle(
              color: AppColors.warmText,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            finance.advice,
            style: const TextStyle(
              color: AppColors.warmMuted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _MetricCard(label: 'Kunlik', value: finance.dailyTotalFormatted),
              _MetricCard(label: 'Haftalik', value: finance.weeklyTotalFormatted),
              _MetricCard(label: 'Oylik', value: finance.monthlyTotalFormatted),
            ],
          ),
        ],
      ),
    );
  }
}

class _FinanceProfileCard extends ConsumerWidget {
  const _FinanceProfileCard({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final finance = summary.financeSummary;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.warmBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kirim va limit',
            style: TextStyle(
              color: AppColors.warmText,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _MetricCard(label: 'Oylik kirim', value: finance.monthlyIncomeFormatted),
              _MetricCard(label: 'Oylik limit', value: finance.monthlyLimitFormatted),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => _openFinanceEditor(context, ref, finance),
              icon: const Icon(Icons.edit_rounded, size: 18),
              label: const Text('Kirim va limitni tahrirlash'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openFinanceEditor(
    BuildContext context,
    WidgetRef ref,
    DashboardFinanceSummary finance,
  ) async {
    final incomeCtrl = TextEditingController(
      text: _onlyDigits(finance.monthlyIncomeFormatted),
    );
    final limitCtrl = TextEditingController(
      text: _onlyDigits(finance.monthlyLimitFormatted),
    );

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.warmCard,
        title: const Text(
          'Kirim va limit',
          style: TextStyle(color: AppColors.warmText),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Field(
              controller: incomeCtrl,
              label: 'Oylik kirim',
              hint: 'Masalan, 8000000',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            _Field(
              controller: limitCtrl,
              label: 'Oylik limit',
              hint: 'Masalan, 4000000',
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Bekor qilish'),
          ),
          ElevatedButton(
            onPressed: () async {
              final income = num.tryParse(incomeCtrl.text.trim()) ?? 0;
              final limit = num.tryParse(limitCtrl.text.trim()) ?? 0;
              await ref.read(expensesServiceProvider).updateFinanceProfile(
                    monthlyIncome: income,
                    monthlyLimit: limit,
                  );
              await refreshExpenses(ref);
              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();
            },
            child: const Text('Saqlash'),
          ),
        ],
      ),
    );
  }
}

class _ExpenseTile extends ConsumerWidget {
  const _ExpenseTile({required this.expense});

  final ExpenseEntry expense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = expense.spentAt == null
        ? ''
        : DateFormat('d MMM, HH:mm').format(expense.spentAt!);

    return Dismissible(
      key: Key(expense.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.red.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.red),
      ),
      onDismissed: (_) async {
        await ref.read(expensesServiceProvider).deleteExpense(expense.id);
        await refreshExpenses(ref);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppColors.warmCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.warmBorder),
        ),
        child: ListTile(
          onTap: () => _showExpenseEditorSheet(
                context,
                ref,
                expense: expense,
              ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          title: Text(
            expense.title.isEmpty ? 'Xarajat' : expense.title,
            style: const TextStyle(
              color: AppColors.warmText,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (expense.note.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  expense.note,
                  style: const TextStyle(color: AppColors.warmMuted),
                ),
              ],
              const SizedBox(height: 6),
              Text(
                '${_categoryLabel(expense.category)}${date.isEmpty ? '' : ' - $date'}',
                style: const TextStyle(
                  color: AppColors.warmMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          trailing: Text(
            expense.displayAmount,
            style: const TextStyle(
              color: AppColors.warmText,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.warmPrimaryLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.warmMuted,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.warmText,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.warmBorder),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: AppColors.warmMuted),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.warmBorder),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.warmMuted,
          height: 1.5,
        ),
      ),
    );
  }
}

class _EmptyExpensesCard extends StatelessWidget {
  const _EmptyExpensesCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.warmBorder),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 42,
            color: AppColors.warmPrimary,
          ),
          SizedBox(height: 14),
          Text(
            'Hozircha xarajat yozilmagan',
            style: TextStyle(
              color: AppColors.warmText,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Pastdagi tugma orqali kirim yoki chiqim yozib borishingiz mumkin.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.warmMuted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: AppColors.warmText),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
      ),
    );
  }
}

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      items: items
          .map(
            (item) => DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            ),
          )
          .toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
      ),
    );
  }
}

String _categoryLabel(String raw) {
  switch (raw) {
    case 'food':
      return 'Oziq-ovqat';
    case 'transport':
      return 'Yo\'l';
    case 'home':
      return 'Uy';
    case 'work':
      return 'Ish';
    default:
      return 'Boshqa';
  }
}

String _onlyDigits(String value) {
  return value.replaceAll(RegExp(r'[^0-9]'), '');
}

Future<void> _showExpenseEditorSheet(
  BuildContext context,
  WidgetRef ref, {
  ExpenseEntry? expense,
}) async {
  final titleCtrl = TextEditingController(text: expense?.title ?? '');
  final amountCtrl = TextEditingController(
    text: expense == null ? '' : '${expense.amount}',
  );
  final noteCtrl = TextEditingController(text: expense?.note ?? '');
  var category = expense?.category.isNotEmpty == true ? expense!.category : 'other';
  var currency = expense?.currency ?? 'UZS';

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: StatefulBuilder(
          builder: (ctx, setState) {
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.warmCard,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.warmBorder),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense == null ? 'Yangi xarajat' : 'Xarajatni tahrirlash',
                    style: const TextStyle(
                      color: AppColors.warmText,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _Field(
                    controller: titleCtrl,
                    label: 'Nomi',
                    hint: 'Masalan, Oziq-ovqat',
                  ),
                  const SizedBox(height: 12),
                  _Field(
                    controller: amountCtrl,
                    label: 'Miqdor',
                    hint: 'Masalan, 250000',
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _DropdownField(
                          label: 'Valyuta',
                          value: currency,
                          items: const ['UZS', 'USD', 'EUR', 'RUB'],
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() => currency = value);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _DropdownField(
                          label: 'Kategoriya',
                          value: category,
                          items: const [
                            'food',
                            'transport',
                            'home',
                            'work',
                            'other',
                          ],
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() => category = value);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _Field(
                    controller: noteCtrl,
                    label: 'Izoh',
                    hint: 'Ixtiyoriy izoh',
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('Bekor qilish'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            final amount = num.tryParse(amountCtrl.text.trim());
                            if (titleCtrl.text.trim().isEmpty || amount == null) {
                              if (!ctx.mounted) return;
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                const SnackBar(
                                  content: Text('Nomi va miqdorni to\'g\'ri kiriting'),
                                ),
                              );
                              return;
                            }

                            final payload = {
                              'title': titleCtrl.text.trim(),
                              'amount': amount,
                              'currency': currency,
                              'category': category,
                              'note': noteCtrl.text.trim(),
                              'spentAt': DateTime.now().toUtc().toIso8601String(),
                            };

                            final service = ref.read(expensesServiceProvider);
                            if (expense == null) {
                              await service.createExpense(payload);
                            } else {
                              await service.updateExpense(expense.id, payload);
                            }

                            await refreshExpenses(ref);
                            if (!ctx.mounted) return;
                            Navigator.of(ctx).pop();
                          },
                          child: const Text('Saqlash'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}
