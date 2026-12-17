import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/core/utils/formatters.dart';
import 'package:vasool_pro/data/models/customer_model.dart';

class LoanFormScreen extends ConsumerStatefulWidget {
  const LoanFormScreen({super.key, this.customerId});

  final String? customerId;

  @override
  ConsumerState<LoanFormScreen> createState() => _LoanFormScreenState();
}

class _LoanFormScreenState extends ConsumerState<LoanFormScreen> {
  final _principalController = TextEditingController(text: '1000');
  final _interestController = TextEditingController(text: '25');
  final _weeksController = TextEditingController(text: '10');
  final _feeController = TextEditingController(text: '0');
  DateTime _loanDate = DateTime.now();
  String? _customerId;
  List<CustomerModel> _customers = [];

  double get _principal => double.tryParse(_principalController.text) ?? 0;
  double get _interest => double.tryParse(_interestController.text) ?? 25;
  int get _weeks => int.tryParse(_weeksController.text) ?? 10;
  double get _total =>
      LoanCalculator.totalRepayment(_principal, _interest);
  double get _weekly =>
      LoanCalculator.weeklyInstallment(_principal, _interest, _weeks);

  @override
  void initState() {
    super.initState();
    _customerId = widget.customerId;
    _loadCustomers();
    for (final c in [_principalController, _interestController, _weeksController]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _principalController.dispose();
    _interestController.dispose();
    _weeksController.dispose();
    _feeController.dispose();
    super.dispose();
  }

  Future<void> _loadCustomers() async {
    _customers = await ref.read(customerRepositoryProvider).getAll();
    setState(() {});
  }

  Future<void> _save() async {
    if (_customerId == null || _principal <= 0) return;
    await ref.read(loanRepositoryProvider).createLoan(
          customerId: _customerId!,
          principal: _principal,
          interestRate: _interest,
          durationWeeks: _weeks,
          processingFee: double.tryParse(_feeController.text) ?? 0,
          loanDate: _loanDate,
        );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.newLoan)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _customerId,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.customer),
            items: _customers
                .map((c) => DropdownMenuItem(
                      value: c.id,
                      child: Text(c.name, overflow: TextOverflow.ellipsis),
                    ),)
                .toList(),
            onChanged: (v) => setState(() => _customerId = v),
          ),
          TextField(
            controller: _principalController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.loanAmount),
          ),
          TextField(
            controller: _interestController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.interestRate),
          ),
          TextField(
            controller: _weeksController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.durationWeeks),
          ),
          TextField(
            controller: _feeController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.processingFee),
          ),
          ListTile(
            title: Text(l10n.loanDate),
            subtitle: Text(DateFormatter.display(_loanDate)),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _loanDate,
                firstDate: DateTime(2020),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (picked != null) setState(() => _loanDate = picked);
            },
          ),
          const SizedBox(height: 16),
          Card(
            color: AppColors.primary.withValues(alpha: 0.08),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${l10n.loanAmount}: ${CurrencyFormatter.format(_principal)}'),
                  Text('${l10n.interestRate}: $_interest%'),
                  Text('${l10n.total}: ${CurrencyFormatter.format(_total)}'),
                  Text('$_weeks ${l10n.weeks}'),
                  Text(
                    '${l10n.weeklyInstallment}: ${CurrencyFormatter.format(_weekly)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
