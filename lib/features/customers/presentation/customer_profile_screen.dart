import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/core/utils/formatters.dart';
import 'package:vasool_pro/data/models/customer_model.dart';
import 'package:vasool_pro/data/models/loan_model.dart';
import 'package:vasool_pro/data/models/collection_model.dart';

class CustomerProfileScreen extends ConsumerStatefulWidget {
  const CustomerProfileScreen({super.key, required this.customerId});

  final String customerId;

  @override
  ConsumerState<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends ConsumerState<CustomerProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  CustomerModel? _customer;
  List<LoanModel> _loans = [];
  List<CollectionModel> _collections = [];
  bool _loading = true;

  static const _dayShortNames = ['அனைத்தும்', 'திங்கள்', 'செவ்வாய்', 'புதன்', 'வியாழன்', 'வெள்ளி', 'சனி', 'ஞாயிறு'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final data = await ref
        .read(customerRepositoryProvider)
        .getWithLoans(widget.customerId);
    if (data == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    _customer = data.customer;
    _loans = data.loans;
    _collections = await ref
        .read(collectionRepositoryProvider)
        .getByCustomer(widget.customerId);
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (_loading || _customer == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0B192C),
          foregroundColor: Colors.white,
          title: Text(l10n.customer),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final c = _customer!;
    final activeLoan = _loans.where((l) => !l.isClosed).firstOrNull;
    final totalPaid = _collections.fold<double>(0, (sum, item) => sum + item.amount);
    final dayLabel = (c.collectionDay >= 1 && c.collectionDay <= 7) ? _dayShortNames[c.collectionDay] : '';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF0B192C),
        foregroundColor: Colors.white,
        title: Text(
          c.name,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: l10n.edit,
            onPressed: () async {
              await context.push('/customers/${widget.customerId}/edit');
              _load();
            },
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: l10n.newLoan,
            onPressed: () async {
              await context.push('/loans/new?customerId=${widget.customerId}');
              _load();
            },
            icon: const Icon(Icons.add_card_outlined),
          ),
        ],
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  // Hero Customer Header Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF0B192C), Color(0xFF1E3A8A)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            // Avatar
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.25), width: 1.5),
                              ),
                              child: Center(
                                child: c.photoPath != null && File(c.photoPath!).existsSync()
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(15),
                                        child: Image.file(
                                          File(c.photoPath!),
                                          width: 60,
                                          height: 60,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    : Text(
                                        c.name.characters.first,
                                        style: const TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            // Name & Badges
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          c.name,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (c.stopOrder > 0)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            '#${c.stopOrder}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (c.fatherName != null && c.fatherName!.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      'த/பெ: ${c.fatherName}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.white.withValues(alpha: 0.8),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      if (dayLabel.isNotEmpty)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF059669),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            '$dayLabel வசூல்',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          c.phone,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Action buttons row (Call, WhatsApp, New Loan)
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF059669),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                onPressed: () => launchUrl(Uri.parse('tel:${c.phone}')),
                                icon: const Icon(Icons.call, size: 16),
                                label: const FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text('அழைக்க', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF16A34A),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                onPressed: () => launchUrl(Uri.parse('https://wa.me/91${c.phone}')),
                                icon: const Icon(Icons.chat_bubble_outline, size: 16),
                                label: const FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text('வாட்ஸ்அப்', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white.withValues(alpha: 0.2),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () => context.push('/customers/${widget.customerId}/edit'),
                              child: const Icon(Icons.edit, size: 18),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Modern Tab Bar Container
                  Container(
                    color: Colors.white,
                    width: double.infinity,
                    child: TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      tabAlignment: TabAlignment.center,
                      indicatorColor: const Color(0xFF1E40AF),
                      indicatorWeight: 3,
                      labelColor: const Color(0xFF1E40AF),
                      unselectedLabelColor: const Color(0xFF64748B),
                      labelPadding: const EdgeInsets.symmetric(horizontal: 14),
                      labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      tabs: const [
                        Tab(text: 'லெட்ஜர்'),
                        Tab(text: 'கடன்கள்'),
                        Tab(text: 'ரசீதுகள்'),
                        Tab(text: 'விபரம்'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            // Tab 1: 10-Week Visual Repayment Matrix & Active Loan
            _RepaymentMatrixTab(
              customer: c,
              activeLoan: activeLoan,
              collections: _collections,
              onRefresh: _load,
            ),
            // Tab 2: All Loans
            _LoansTab(loans: _loans),
            // Tab 3: Receipts
            _CollectionsTab(collections: _collections),
            // Tab 4: KYC & Profile
            _DocumentsTab(customer: c, totalPaid: totalPaid),
          ],
        ),
      ),
    );
  }
}

/// Screen 6: 10-Week Visual Repayment Ledger Matrix
class _RepaymentMatrixTab extends StatelessWidget {
  const _RepaymentMatrixTab({
    required this.customer,
    required this.activeLoan,
    required this.collections,
    required this.onRefresh,
  });

  final CustomerModel customer;
  final LoanModel? activeLoan;
  final List<CollectionModel> collections;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    if (activeLoan == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.account_balance_wallet_outlined, size: 64, color: Color(0xFFCBD5E1)),
              const SizedBox(height: 16),
              const Text(
                'தற்போது நேரடி கடன் ஏதுமில்லை',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF334155)),
              ),
              const SizedBox(height: 6),
              const Text(
                'புதிய வாரம் அல்லது நாள் கடனைத் துவங்குங்கள்',
                style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E40AF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => context.push('/loans/new?customerId=${customer.id}'),
                icon: const Icon(Icons.add_card),
                label: const Text('புதிய கடன் துவங்க', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      );
    }

    final loan = activeLoan!;
    final totalWeeks = loan.durationWeeks > 0 ? loan.durationWeeks : 10;
    final weeklyDue = loan.weeklyInstallment;
    final paidAmount = loan.paidAmount;
    final remaining = loan.remainingAmount;
    final paidWeeksFloat = weeklyDue > 0 ? (paidAmount / weeklyDue) : 0;
    final completedWeeks = paidWeeksFloat.floor();
    final progress = (loan.totalRepayment > 0)
        ? (paidAmount / loan.totalRepayment).clamp(0.0, 1.0)
        : 0.0;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
        children: [
          // Active Loan Status Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(Icons.confirmation_number_outlined, size: 16, color: Color(0xFF1E40AF)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'கடன் எண்: ${loan.loanNumber}',
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF1E40AF)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'மொத்தம் $totalWeeks வாரங்கள்',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF1E40AF)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Balance & Due Row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('மீதி தொகை (Balance)', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              CurrencyFormatter.format(remaining),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFDC2626),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 36, color: const Color(0xFFE2E8F0)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('வாரத் தவணை (Weekly Due)', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              CurrencyFormatter.format(weeklyDue),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF059669),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Progress Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFE2E8F0),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF059669)),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'செலுத்தியது: ${CurrencyFormatter.format(paidAmount)}',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                    ),
                    Text(
                      '${(progress * 100).toInt()}% முடிந்தது',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF059669)),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 10-WEEK VISUAL REPAYMENT LEDGER MATRIX
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Row(
                  children: [
                    Icon(Icons.grid_view_rounded, size: 18, color: Color(0xFF0B192C)),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'வாரத் தவணை மேட்ரிக்ஸ் (Installment Matrix)',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF0B192C)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$completedWeeks / $totalWeeks வாரங்கள்',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF1E40AF)),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Matrix Grid: 5 columns
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalWeeks,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 0.68,
            ),
            itemBuilder: (context, idx) {
              final weekNum = idx + 1;
              final isPaid = weekNum <= completedWeeks;
              final isCurrentDue = weekNum == (completedWeeks + 1);

              Color bgColor;
              Color borderColor;
              Color textColor;
              Widget iconWidget;

              if (isPaid) {
                bgColor = const Color(0xFFECFDF5);
                borderColor = const Color(0xFF10B981);
                textColor = const Color(0xFF065F46);
                iconWidget = const Icon(Icons.check_circle, size: 18, color: Color(0xFF059669));
              } else if (isCurrentDue) {
                bgColor = const Color(0xFFFEF3C7);
                borderColor = const Color(0xFFF59E0B);
                textColor = const Color(0xFF92400E);
                iconWidget = const Icon(Icons.access_time_filled, size: 18, color: Color(0xFFD97706));
              } else {
                bgColor = const Color(0xFFF8FAFC);
                borderColor = const Color(0xFFCBD5E1);
                textColor = const Color(0xFF64748B);
                iconWidget = const Icon(Icons.radio_button_unchecked, size: 16, color: Color(0xFF94A3B8));
              }

              return Container(
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: borderColor, width: isCurrentDue ? 1.5 : 1),
                ),
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'வாரம் $weekNum',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    iconWidget,
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '₹${weeklyDue.toInt()}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: textColor,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 16),

          // Legend
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              _buildLegend(const Color(0xFF10B981), 'செலுத்தியது (Paid)'),
              _buildLegend(const Color(0xFFF59E0B), 'இன்றைய தவணை (Due)'),
              _buildLegend(const Color(0xFF94A3B8), 'வரவிருப்பது (Upcoming)'),
            ],
          ),

          const SizedBox(height: 24),

          // Quick Collection Trigger Button
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E40AF),
                foregroundColor: Colors.white,
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                context.push('/quick-pay?customerId=${customer.id}&amount=$weeklyDue');
              },
              icon: const Icon(Icons.bolt, color: Colors.amber),
              label: Text(
                'வசூல் செய் (Collect ${CurrencyFormatter.format(weeklyDue)})',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend(Color color, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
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
    if (loans.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.history_outlined, size: 54, color: Color(0xFFCBD5E1)),
            const SizedBox(height: 12),
            Text(l10n.noData, style: const TextStyle(fontSize: 15, color: Color(0xFF64748B))),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: loans.length,
      itemBuilder: (_, i) {
        final loan = loans[i];
        final isClosed = loan.isClosed;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'கடன் எண்: ${loan.loanNumber}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF0B192C)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isClosed ? const Color(0xFFEFF6FF) : const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      isClosed ? 'முடிந்தது (Closed)' : 'நடைமுறையில் (Active)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isClosed ? const Color(0xFF64748B) : const Color(0xFF059669),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('அசல் தொகை', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                        Text(
                          CurrencyFormatter.format(loan.principal),
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('மொத்த வசூல்', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                        Text(
                          CurrencyFormatter.format(loan.totalRepayment),
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF1E40AF)),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('மீதி இருப்பு', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                        Text(
                          CurrencyFormatter.format(loan.remainingAmount),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: isClosed ? const Color(0xFF64748B) : const Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'துவங்கிய நாள்: ${DateFormatter.display(loan.loanDate)} • தவணை: ${CurrencyFormatter.format(loan.weeklyInstallment)}/வாரம்',
                style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
              ),
            ],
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
    if (collections.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.receipt_long_outlined, size: 54, color: Color(0xFFCBD5E1)),
            const SizedBox(height: 12),
            Text(l10n.noData, style: const TextStyle(fontSize: 15, color: Color(0xFF64748B))),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: collections.length,
      itemBuilder: (_, i) {
        final c = collections[i];
        final isVoided = c.isRevoked;

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isVoided ? const Color(0xFFF1F5F9) : const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isVoided ? Icons.block : Icons.check_circle_outline,
                  color: isVoided ? const Color(0xFF94A3B8) : const Color(0xFF059669),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      CurrencyFormatter.format(c.amount),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        decoration: isVoided ? TextDecoration.lineThrough : null,
                        color: isVoided ? const Color(0xFF94A3B8) : const Color(0xFF0B192C),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${DateFormatter.display(c.collectionDate)} • ரசீது #${c.receiptNumber}',
                      style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: Color(0xFF94A3B8)),
                onPressed: () => context.push('/receipt/${c.id}'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DocumentsTab extends StatelessWidget {
  const _DocumentsTab({required this.customer, required this.totalPaid});
  final CustomerModel customer;
  final double totalPaid;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Aadhaar Card
        _buildInfoCard(
          icon: Icons.badge_outlined,
          title: 'ஆதார் எண் (Aadhaar)',
          subtitle: customer.aadhar?.isNotEmpty == true ? customer.aadhar! : 'சேர்க்கப்படவில்லை',
          badgeText: customer.aadhar?.isNotEmpty == true ? 'சரிபார்க்கப்பட்டது' : 'இல்லை',
          badgeColor: customer.aadhar?.isNotEmpty == true ? const Color(0xFF059669) : const Color(0xFFD97706),
        ),
        const SizedBox(height: 10),
        // Address Card
        _buildInfoCard(
          icon: Icons.location_on_outlined,
          title: 'முகவரி (Address)',
          subtitle: customer.address?.isNotEmpty == true ? customer.address! : 'சேர்க்கப்படவில்லை',
        ),
        const SizedBox(height: 10),
        // Total Lifetime Paid Card
        _buildInfoCard(
          icon: Icons.payments_outlined,
          title: 'இதுவரை செலுத்திய மொத்தத் தொகை',
          subtitle: CurrencyFormatter.format(totalPaid),
          subtitleColor: const Color(0xFF059669),
        ),
        if (customer.notes != null && customer.notes!.trim().isNotEmpty) ...[
          const SizedBox(height: 10),
          _buildInfoCard(
            icon: Icons.sticky_note_2_outlined,
            title: 'குறிப்புகள் (Notes)',
            subtitle: customer.notes!,
          ),
        ],
      ],
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String subtitle,
    Color? subtitleColor,
    String? badgeText,
    Color? badgeColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: const Color(0xFF1E40AF)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: subtitleColor ?? const Color(0xFF0B192C),
                  ),
                ),
              ],
            ),
          ),
          if (badgeText != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: (badgeColor ?? const Color(0xFF059669)).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                badgeText,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: badgeColor ?? const Color(0xFF059669),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
