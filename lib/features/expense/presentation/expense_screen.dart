import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/localization/app_strings.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/core/utils/formatters.dart';
import 'package:vasool_pro/data/models/collection_model.dart';
import 'package:vasool_pro/features/auth/providers/auth_provider.dart';

final expensesProvider = FutureProvider.autoDispose((ref) async {
  return ref.read(expenseRepositoryProvider).getAll();
});

class ExpenseScreen extends ConsumerWidget {
  const ExpenseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final expensesAsync = ref.watch(expensesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.expense)),
      body: expensesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (expenses) {
          if (expenses.isEmpty) {
            return Center(child: Text(l10n.noData));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: expenses.length,
            itemBuilder: (_, i) {
              final e = expenses[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.warning.withValues(alpha: 0.15),
                    child: const Icon(Icons.receipt, color: AppColors.warning),
                  ),
                  title: Text(
                    CurrencyFormatter.format(e.amount),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${_categoryLabel(l10n, e.category)} • ${DateFormatter.display(e.expenseDate)}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      await ref
                          .read(expenseRepositoryProvider)
                          .delete(e.id);
                      ref.invalidate(expensesProvider);
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  String _categoryLabel(AppStrings l10n, ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.fuel:
        return l10n.expenseCategory(ExpenseCategoryKey.fuel);
      case ExpenseCategory.travel:
        return l10n.expenseCategory(ExpenseCategoryKey.travel);
      case ExpenseCategory.salary:
        return l10n.expenseCategory(ExpenseCategoryKey.salary);
      case ExpenseCategory.office:
        return l10n.expenseCategory(ExpenseCategoryKey.office);
      case ExpenseCategory.other:
        return l10n.expenseCategory(ExpenseCategoryKey.other);
    }
  }

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final amountController = TextEditingController();
    var category = ExpenseCategory.fuel;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: StatefulBuilder(
            builder: (_, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.newExpense,
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<ExpenseCategory>(
                    value: category,
                    decoration: InputDecoration(labelText: l10n.expense),
                    items: ExpenseCategory.values
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(_categoryLabel(l10n, c)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => category = v!),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: l10n.amount),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () async {
                      final amount = double.tryParse(amountController.text);
                      if (amount == null) return;
                      final user = ref.read(currentUserProvider);
                      await ref.read(expenseRepositoryProvider).create(
                            category: category,
                            amount: amount,
                            expenseDate: DateTime.now(),
                            createdBy: user?.id,
                          );
                      ref.invalidate(expensesProvider);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: Text(l10n.save),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
