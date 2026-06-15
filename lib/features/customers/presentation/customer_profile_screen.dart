import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/core/utils/formatters.dart';
import 'package:vasool_pro/data/models/customer_model.dart';
import 'package:vasool_pro/data/models/loan_model.dart';
import 'package:vasool_pro/data/models/collection_model.dart';

class CustomerProfileScreen extends ConsumerStatefulWidget {
  const CustomerProfileScreen({super.key, required this.customerId});

  final String customerId;

  @override
  ConsumerState<CustomerProfileScreen> createState() =>
      _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends ConsumerState<CustomerProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  CustomerModel? _customer;
  List<LoanModel> _loans = [];
  List<CollectionModel> _collections = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _load();
  }

  Future<void> _load() async {
    final data = await ref
        .read(customerRepositoryProvider)
        .getWithLoans(widget.customerId);
    if (data == null) {
      setState(() => _loading = false);
      return;
    }
    _customer = data.customer;
    _loans = data.loans;
    _collections = await ref
        .read(collectionRepositoryProvider)
        .getByCustomer(widget.customerId);
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_loading || _customer == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.customer)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final activeLoan = _loans.where((l) => !l.isClosed).firstOrNull;
    final totalPaid =
        _collections.fold<double>(0, (sum, c) => sum + c.amount);

    return Scaffold(
      appBar: AppBar(
        title: Text(_customer!.name),
        actions: [
          IconButton(
            onPressed: () =>
                context.push('/customers/${widget.customerId}/edit'),
            icon: const Icon(Icons.edit),
          ),
          IconButton(
            onPressed: () =>
                context.push('/loans/new?customerId=${widget.customerId}'),
            icon: const Icon(Icons.add_card),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.overview),
            Tab(text: l10n.loans),
            Tab(text: l10n.collections),
            Tab(text: l10n.documents),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _OverviewTab(
            customer: _customer!,
            activeLoan: activeLoan,
            totalPaid: totalPaid,
          ),
          _LoansTab(loans: _loans),
          _CollectionsTab(collections: _collections),
          Center(child: Text(l10n.documents)),
        ],
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({
    required this.customer,
    required this.activeLoan,
    required this.totalPaid,
  });

  final CustomerModel customer;
  final LoanModel? activeLoan;
  final double totalPaid;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CircleAvatar(
          radius: 48,
          backgroundColor: AppColors.primary.withValues(alpha: 0.15),
          child: Text(
            customer.name.characters.first,
            style: const TextStyle(fontSize: 32),
          ),
        ),
        const SizedBox(height: 16),
        _InfoTile(l10n.phone, customer.phone),
        if (customer.fatherName != null)
          _InfoTile(l10n.fatherName, customer.fatherName!),
        if (customer.address != null)
          _InfoTile(l10n.address, customer.address!),
        if (activeLoan != null) ...[
          const Divider(height: 32),
          _InfoTile(
            l10n.remainingAmount,
            CurrencyFormatter.format(activeLoan!.remainingAmount),
          ),
          _InfoTile(
            l10n.weeklyInstallment,
            CurrencyFormatter.format(activeLoan!.weeklyInstallment),
          ),
        ],
        _InfoTile(l10n.totalPaid, CurrencyFormatter.format(totalPaid)),
      ],
    );
  }
}

class _LoansTab extends StatelessWidget {
  const _LoansTab({required this.loans});
  final List<LoanModel> loans;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (loans.isEmpty) return Center(child: Text(l10n.noData));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: loans.length,
      itemBuilder: (_, i) {
        final loan = loans[i];
        return Card(
          child: ListTile(
            title: Text(loan.loanNumber),
            subtitle: Text(
              '${CurrencyFormatter.format(loan.principal)} → ${CurrencyFormatter.format(loan.totalRepayment)}',
            ),
            trailing: Chip(
              label: Text(
                loan.isClosed ? l10n.paid : l10n.pending,
                style: const TextStyle(fontSize: 12),
              ),
              backgroundColor: loan.isClosed
                  ? AppColors.success.withValues(alpha: 0.15)
                  : AppColors.warning.withValues(alpha: 0.15),
            ),
          ),
        );
      },
    );
  }
}

class _CollectionsTab extends StatelessWidget {
  const _CollectionsTab({required this.collections});
  final List<CollectionModel> collections;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (collections.isEmpty) return Center(child: Text(l10n.noData));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: collections.length,
      itemBuilder: (_, i) {
        final c = collections[i];
        return ListTile(
          title: Text(CurrencyFormatter.format(c.amount)),
          subtitle: Text(DateFormatter.display(c.collectionDate)),
          trailing: Text(c.receiptNumber),
        );
      },
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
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
