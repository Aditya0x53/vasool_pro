import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/widgets/responsive_bottom_sheet.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/localization/app_strings.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/core/utils/formatters.dart';
import 'package:vasool_pro/data/models/collection_model.dart';
import 'package:vasool_pro/features/auth/providers/auth_provider.dart';

final expensesProvider = FutureProvider.autoDispose<List<ExpenseModel>>((ref) async {
  return ref.read(expenseRepositoryProvider).getAll();
});

class ExpenseScreen extends ConsumerWidget {
  const ExpenseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final expensesAsync = ref.watch(expensesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF0B192C),
        foregroundColor: Colors.white,
        title: Text(
          l10n.expense,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: l10n.newExpense,
            onPressed: () => _showAddDialog(context, ref),
            icon: const Icon(Icons.add_circle_outline, color: Colors.white),
          ),
        ],
      ),
      body: expensesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (expenses) {
          final now = DateTime.now();
          final todayExpenses = expenses.where((e) =>
              e.expenseDate.year == now.year &&
              e.expenseDate.month == now.month &&
              e.expenseDate.day == now.day,).toList();

          final todayTotal = todayExpenses.fold<double>(0, (sum, e) => sum + e.amount);
          final overallTotal = expenses.fold<double>(0, (sum, e) => sum + e.amount);

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(expensesProvider),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              children: [
                // Daily Spending Summary Hero Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0B192C), Color(0xFF1E3A8A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: Text(
                              'இன்றைய செலவு (Today)',
                              style: TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${todayExpenses.length} செலவுகள்',
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          CurrencyFormatter.format(todayTotal),
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1, color: Color(0x33FFFFFF)),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'மொத்த செலவுகள் (All Time):',
                            style: TextStyle(fontSize: 12, color: Color(0xFFCBD5E1)),
                          ),
                          Text(
                            CurrencyFormatter.format(overallTotal),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    const Icon(Icons.receipt_long, size: 18, color: Color(0xFF0B192C)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'செலவுப் பதிவுகள் (${expenses.length})',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0B192C),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                if (expenses.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Column(
                        children: [
                          const Icon(Icons.account_balance_wallet_outlined, size: 54, color: Color(0xFFCBD5E1)),
                          const SizedBox(height: 12),
                          Text(
                            l10n.noData,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'செலவு எதுவும் பதிவு செய்யப்படவில்லை',
                            style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...expenses.map((e) {
                    final meta = _getCategoryMeta(e.category);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Category Icon Container
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: meta.bgColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: meta.borderColor),
                            ),
                            child: Center(
                              child: Text(meta.emoji, style: const TextStyle(fontSize: 20)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Category & Date
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _categoryLabel(l10n, e.category),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0B192C),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  DateFormatter.display(e.expenseDate),
                                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                ),
                              ],
                            ),
                          ),
                          // Amount in Red
                          Text(
                            CurrencyFormatter.format(e.amount),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                          const SizedBox(width: 6),
                          // Delete action
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Color(0xFF94A3B8), size: 19),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('செலவை நீக்கவா?'),
                                  content: Text('${CurrencyFormatter.format(e.amount)} செலவை நிச்சயமாக நீக்க விரும்புகிறீர்களா?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, false),
                                      child: Text(l10n.cancel),
                                    ),
                                    FilledButton(
                                      style: FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
                                      onPressed: () => Navigator.pop(ctx, true),
                                      child: Text(l10n.delete),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                await ref.read(expenseRepositoryProvider).delete(e.id);
                                ref.invalidate(expensesProvider);
                              }
                            },
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF1E40AF),
        foregroundColor: Colors.white,
        elevation: 3,
        onPressed: () => _showAddDialog(context, ref),
        icon: const Icon(Icons.add),
        label: Text(
          l10n.newExpense,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
      ),
    );
  }

  String _categoryLabel(AppStrings l10n, ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.fuel:
        return 'பெட்ரோல் / டீசல் (Fuel)';
      case ExpenseCategory.travel:
        return 'பயணம் (Travel)';
      case ExpenseCategory.salary:
        return 'சம்பளம் (Salary)';
      case ExpenseCategory.office:
        return 'அலுவலகம் (Office)';
      case ExpenseCategory.other:
        return 'இதர செலவு (Other)';
    }
  }

  _CategoryMeta _getCategoryMeta(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.fuel:
        return const _CategoryMeta('⛽', Color(0xFFFFF7ED), Color(0xFFFED7AA));
      case ExpenseCategory.travel:
        return const _CategoryMeta('🛵', Color(0xFFEFF6FF), Color(0xFFBFDBFE));
      case ExpenseCategory.salary:
        return const _CategoryMeta('💼', Color(0xFFFAF5FF), Color(0xFFE9D5FF));
      case ExpenseCategory.office:
        return const _CategoryMeta('🏢', Color(0xFFEEF2FF), Color(0xFFC7D2FE));
      case ExpenseCategory.other:
        return const _CategoryMeta('📦', Color(0xFFF8FAFC), Color(0xFFE2E8F0));
    }
  }

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final amountController = TextEditingController();
    var category = ExpenseCategory.fuel;

    await ResponsiveBottomSheet.show(
      context: context,
      title: 'புதிய செலவு பதிவு (Add Expense)',
      titleIcon: Icons.receipt_long,
      titleIconColor: const Color(0xFF1E40AF),
      actionButton: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1E40AF),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: () async {
          final amount = double.tryParse(amountController.text);
          if (amount == null || amount <= 0) return;
          final user = ref.read(currentUserProvider);
          await ref.read(expenseRepositoryProvider).create(
                category: category,
                amount: amount,
                expenseDate: DateTime.now(),
                createdBy: user?.id,
              );
          ref.invalidate(expensesProvider);
          if (context.mounted) Navigator.pop(context);
        },
        child: const Text(
          'செலவைச் சேமி (Save Expense)',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: StatefulBuilder(
            builder: (_, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('செலவு வகை (Category):', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ExpenseCategory.values.map((c) {
                      final meta = _getCategoryMeta(c);
                      final isSel = c == category;
                      return ChoiceChip(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(meta.emoji),
                            const SizedBox(width: 4),
                            Text(_categoryLabel(l10n, c)),
                          ],
                        ),
                        selected: isSel,
                        selectedColor: const Color(0xFFEFF6FF),
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: isSel ? const Color(0xFF1E40AF) : const Color(0xFFCBD5E1),
                          width: isSel ? 1.5 : 1,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                          color: isSel ? const Color(0xFF1E40AF) : const Color(0xFF334155),
                        ),
                        onSelected: (selected) {
                          if (selected) setState(() => category = c);
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 16),

                  // Amount TextField
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    decoration: InputDecoration(
                      labelText: l10n.amount,
                      prefixText: '₹ ',
                      prefixStyle: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF1E40AF)),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Quick Amount Chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [50, 100, 200, 500, 1000].map((quick) {
                      return InkWell(
                        onTap: () {
                          final current = int.tryParse(amountController.text) ?? 0;
                          amountController.text = (current + quick).toString();
                        },
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFCBD5E1)),
                          ),
                          child: Text(
                            '+₹$quick',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF475569)),
                          ),
                        ),
                      );
                    }).toList(),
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

class _CategoryMeta {
  const _CategoryMeta(this.emoji, this.bgColor, this.borderColor);
  final String emoji;
  final Color bgColor;
  final Color borderColor;
}
