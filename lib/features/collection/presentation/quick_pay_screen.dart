import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/core/services/location_service.dart';
import 'package:vasool_pro/data/models/customer_model.dart';
import 'package:vasool_pro/features/auth/providers/auth_provider.dart';
import 'package:vasool_pro/features/collection/presentation/collection_screen.dart';
import 'package:vasool_pro/features/dashboard/presentation/dashboard_screen.dart';

class QuickPayScreen extends ConsumerStatefulWidget {
  const QuickPayScreen({super.key});

  @override
  ConsumerState<QuickPayScreen> createState() => _QuickPayScreenState();
}

class _QuickPayScreenState extends ConsumerState<QuickPayScreen> {
  final _searchController = TextEditingController();
  final _amountController = TextEditingController();
  CustomerModel? _selected;
  List<CustomerModel> _results = [];
  bool _saving = false;

  @override
  void dispose() {
    _searchController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.length < 2) {
      setState(() => _results = []);
      return;
    }
    final repo = ref.read(customerRepositoryProvider);
    final results = await repo.search(query);
    setState(() => _results = results);
    if (results.length == 1) {
      setState(() => _selected = results.first);
    }
  }

  Future<void> _save() async {
    if (_selected == null || _amountController.text.isEmpty) return;
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) return;

    setState(() => _saving = true);
    try {
      final user = ref.read(currentUserProvider);
      final location =
          await ref.read(locationServiceProvider).getCurrentPosition();
      final loans =
          await ref.read(loanRepositoryProvider).getByCustomer(_selected!.id);
      final activeLoan = loans.where((l) => !l.isClosed).firstOrNull;

      final collection = await ref.read(collectionRepositoryProvider).recordCollection(
            customerId: _selected!.id,
            loanId: activeLoan?.id,
            amount: amount,
            paymentType: PaymentType.full,
            collectorId: user?.id,
            areaId: _selected!.areaId,
            latitude: location.position?.latitude,
            longitude: location.position?.longitude,
          );

      ref.invalidate(collectionsProvider);
      ref.invalidate(dashboardStatsProvider);

      if (mounted) {
        context.go('/receipt/${collection.id}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.quickPay)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.search,
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.customerName,
              ),
              onChanged: _search,
            ),
            if (_selected != null)
              Card(
                color: AppColors.primary.withValues(alpha: 0.1),
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.person),
                  ),
                  title: Text(_selected!.name),
                  subtitle: Text(_selected!.phone),
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() => _selected = null),
                  ),
                ),
              ),
            if (_results.isNotEmpty && _selected == null)
              Expanded(
                child: ListView.builder(
                  itemCount: _results.length,
                  itemBuilder: (_, i) {
                    final c = _results[i];
                    return ListTile(
                      title: Text(c.name),
                      subtitle: Text(c.phone),
                      onTap: () => setState(() {
                        _selected = c;
                        _results = [];
                        _searchController.text = c.name;
                      }),
                    );
                  },
                ),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.amount,
                prefixText: '₹ ',
              ),
            ),
            const Spacer(),
            FilledButton(
              onPressed: _saving || _selected == null ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _saving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull {
    final it = iterator;
    if (it.moveNext()) return it.current;
    return null;
  }
}
