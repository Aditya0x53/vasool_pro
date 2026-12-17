import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/core/services/whatsapp_service.dart';
import 'package:vasool_pro/core/utils/formatters.dart';
import 'package:vasool_pro/data/models/customer_model.dart';
import 'package:vasool_pro/data/models/collection_model.dart';
import 'package:vasool_pro/data/models/loan_model.dart';
import 'package:vasool_pro/features/collection/presentation/revoke_collection_dialog.dart';

/// Data class for holding receipt information
class ReceiptData {
  final CollectionModel collection;
  final CustomerModel customer;
  final LoanModel? loan;
  final String? collectorName;

  const ReceiptData({
    required this.collection,
    required this.customer,
    this.loan,
    this.collectorName,
  });
}

class ReceiptScreen extends ConsumerWidget {
  const ReceiptScreen({super.key, required this.collectionId});

  final String collectionId;

  void _navigateBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _navigateBack(context);
      },
      child: FutureBuilder<ReceiptData?>(
        future: _loadReceiptData(ref),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => _navigateBack(context),
                ),
                title: Text(l10n.receipt),
              ),
              body: const Center(child: CircularProgressIndicator()),
            );
          }
          if (!snapshot.hasData) {
            return Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => _navigateBack(context),
                ),
                title: Text(l10n.receipt),
              ),
              body: Center(child: Text(l10n.noData)),
            );
          }

          final data = snapshot.data!;
          final isRevoked = data.collection.isRevoked;

          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: 'Back',
                onPressed: () => _navigateBack(context),
              ),
              title: Text(l10n.receipt),
              actions: [
                if (!isRevoked)
                  IconButton(
                    icon: const Icon(Icons.undo, color: AppColors.error),
                    tooltip: 'ரசீதை ரத்து செய் (Revoke)',
                    onPressed: () async {
                      final revoked = await RevokeCollectionDialog.show(
                        context,
                        collection: data.collection,
                        customerName: data.customer.name,
                      );
                      if (revoked == true && context.mounted) {
                        _navigateBack(context);
                      }
                    },
                  ),
                IconButton(
                  icon: const Icon(Icons.home_outlined),
                  tooltip: 'Home',
                  onPressed: () => context.go('/home'),
                ),
              ],
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isRevoked)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.error),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.cancel,
                              color: AppColors.error, size: 28,),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'ரசீது ரத்து செய்யப்பட்டது (REVOKED)',
                                  style: TextStyle(
                                    color: AppColors.error,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                if (data.collection.revokeReason != null)
                                  Text(
                                    'காரணம்: ${data.collection.revokeReason}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  _buildHeader(context, data),
                  const SizedBox(height: 24),
                  _buildReceiptInfo(context, data),
                  const SizedBox(height: 16),
                  _buildCustomerInfo(context, data),
                  if (data.loan != null) ...[
                    const SizedBox(height: 16),
                    _buildLoanInfo(context, data.loan!),
                  ],
                  if (data.collection.notes?.isNotEmpty == true) ...[
                    const SizedBox(height: 16),
                    _buildNotes(context, data.collection.notes!),
                  ],
                  const SizedBox(height: 24),
                  _buildAmountSummary(context, data),
                ],
              ),
            ),
            bottomNavigationBar: SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () => _navigateBack(context),
                        icon: const Icon(Icons.home),
                        label: Text(l10n.isTamil ? 'முகப்பு' : 'Home'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: isRevoked
                          ? FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.grey,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                              ),
                              onPressed: null,
                              icon: const Icon(Icons.block),
                              label: const Text('ரத்து செய்யப்பட்ட ரசீது'),
                            )
                          : FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF25D366),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                              ),
                              onPressed: () {
                                ref.read(whatsAppServiceProvider).shareReceipt(
                                      customer: data.customer,
                                      collection: data.collection,
                                      loan: data.loan,
                                    );
                              },
                              icon: const Icon(Icons.chat),
                              label: Text(l10n.shareWhatsApp),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ReceiptData data) {
    final l10n = context.l10n;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text(
                AppConstants.appName,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.receipt,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '${l10n.receiptNumber}: ${data.collection.receiptNumber}',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          '${l10n.date}: ${DateFormatter.displayWithTime(data.collection.collectionDate)}',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildReceiptInfo(BuildContext context, ReceiptData data) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.receipt,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(height: 24),
            _buildInfoRow(
                context, l10n.receiptNumber, data.collection.receiptNumber,),
            _buildInfoRow(context, l10n.date,
                DateFormatter.displayWithTime(data.collection.collectionDate),),
            _buildInfoRow(context, l10n.date,
                DateFormatter.formatTime(data.collection.collectionDate),),
            if (data.collectorName != null) ...[
              _buildInfoRow(context, l10n.collector, data.collectorName!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerInfo(BuildContext context, ReceiptData data) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.customer,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(height: 24),
            _buildInfoRow(context, l10n.customerName, data.customer.name),
            if (data.customer.phone.isNotEmpty) ...[
              _buildInfoRow(context, l10n.phone, data.customer.phone),
            ],
            if (data.customer.address?.isNotEmpty == true) ...[
              _buildInfoRow(context, l10n.address, data.customer.address!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLoanInfo(BuildContext context, LoanModel loan) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.loan,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(height: 24),
            _buildInfoRow(context, l10n.loanNumber, loan.loanNumber),
            _buildInfoRow(context, l10n.loanAmount,
                CurrencyFormatter.formatDecimal(loan.principal),),
            _buildInfoRow(context, l10n.totalRepayment,
                CurrencyFormatter.formatDecimal(loan.totalRepayment),),
            _buildInfoRow(context, l10n.weeklyInstallment,
                CurrencyFormatter.formatDecimal(loan.weeklyInstallment),),
            _buildInfoRow(context, l10n.weeks, '${loan.durationWeeks}'),
          ],
        ),
      ),
    );
  }

  Widget _buildNotes(BuildContext context, String notes) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.notes,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(height: 16),
            Text(
              notes,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountSummary(BuildContext context, ReceiptData data) {
    final l10n = context.l10n;
    final total = data.collection.amount + data.collection.penalty;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.totalRepayment,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(height: 24),
            _buildInfoRow(context, l10n.amount,
                CurrencyFormatter.formatDecimal(data.collection.amount),),
            if (data.collection.penalty > 0) ...[
              _buildInfoRow(
                  context,
                  l10n.penaltyCollection,
                  CurrencyFormatter.formatDecimal(data.collection.penalty),),
            ],
            Divider(height: 16, color: Theme.of(context).dividerColor),
            _buildInfoRow(
              context,
              l10n.total,
              CurrencyFormatter.formatDecimal(total),
              isBold: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value,
      {bool isBold = false,}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Future<ReceiptData?> _loadReceiptData(WidgetRef ref) async {
    final collection =
        await ref.read(collectionRepositoryProvider).getById(collectionId);
    if (collection == null) return null;

    final customer = await ref
        .read(customerRepositoryProvider)
        .getById(collection.customerId);
    if (customer == null) return null;

    LoanModel? loan;
    if (collection.loanId != null) {
      loan = await ref
          .read(loanRepositoryProvider)
          .getById(collection.loanId!);
    }

    String? collectorName;
    if (collection.collectorId != null) {
      final user = await ref.read(authRepositoryProvider).getUserById(
            collection.collectorId!,
          );
      collectorName = user?.name;
    }

    return ReceiptData(
      collection: collection,
      customer: customer,
      loan: loan,
      collectorName: collectorName,
    );
  }
}
