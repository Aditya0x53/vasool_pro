import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/core/services/export_service.dart';
import 'package:vasool_pro/core/services/report_data_service.dart';
import 'package:vasool_pro/core/utils/formatters.dart';
import 'package:vasool_pro/core/widgets/responsive_bottom_sheet.dart';
import 'package:vasool_pro/core/widgets/voice_search_field.dart';
import 'package:vasool_pro/data/models/area_model.dart';
import 'package:vasool_pro/features/dashboard/presentation/dashboard_screen.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  DateTime? _fromDate;
  DateTime? _toDate;
  AreaModel? _selectedArea;
  String _activePreset = 'month'; // 'today', 'week', 'month', 'custom'

  PaidCustomerReportSummary? _paidSummary;
  bool _loadingPaid = true;
  bool _exporting = false;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _applyPreset('month', initial: true);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyPreset(String preset, {bool initial = false}) {
    final now = DateTime.now();
    DateTime from;
    DateTime to = now;
    if (preset == 'today') {
      from = DateTime(now.year, now.month, now.day);
    } else if (preset == 'week') {
      from = now.subtract(Duration(days: now.weekday - 1));
    } else {
      from = DateTime(now.year, now.month, 1);
    }

    if (initial) {
      _activePreset = preset;
      _fromDate = from;
      _toDate = to;
      _loadPaidSummary();
    } else {
      setState(() {
        _activePreset = preset;
        _fromDate = from;
        _toDate = to;
      });
      _loadPaidSummary();
    }
  }

  Future<void> _loadPaidSummary() async {
    if (mounted) setState(() => _loadingPaid = true);
    try {
      final now = DateTime.now();
      final summary = await ref.read(reportDataServiceProvider).getPaidCollections(
            fromDate: _fromDate ?? DateTime(now.year, now.month, 1),
            toDate: _toDate ?? now,
            areaId: _selectedArea?.id,
          );
      if (mounted) {
        setState(() {
          _paidSummary = summary;
          _loadingPaid = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingPaid = false);
    }
  }

  Future<void> _pickFromDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _fromDate ?? DateTime.now().subtract(const Duration(days: 30)),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _fromDate = picked;
        _activePreset = 'custom';
      });
      _loadPaidSummary();
    }
  }

  Future<void> _pickToDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _toDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _toDate = picked;
        _activePreset = 'custom';
      });
      _loadPaidSummary();
    }
  }

  Future<void> _pickArea() async {
    final areas = await ref.read(areaRepositoryProvider).getAll();
    if (!mounted) return;

    var picked = false;
    AreaModel? result;

    await ResponsiveBottomSheet.show<void>(
      context: context,
      title: 'ஏரியா வடிகட்டுதல் (Filter Area)',
      titleIcon: Icons.location_on,
      titleIconColor: const Color(0xFF1E40AF),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading:
                const Icon(Icons.all_inclusive, color: Color(0xFF1E40AF)),
            title: const Text('அனைத்து ஏரியா (All Areas)'),
            trailing: _selectedArea == null
                ? const Icon(Icons.check, color: Color(0xFF1E40AF))
                : null,
            onTap: () {
              picked = true;
              result = null;
              Navigator.pop(ctx);
            },
          ),
          ...areas.map(
            (area) => ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: Text(area.name),
              trailing: _selectedArea?.id == area.id
                  ? const Icon(Icons.check, color: Color(0xFF1E40AF))
                  : null,
              onTap: () {
                picked = true;
                result = area;
                Navigator.pop(ctx);
              },
            ),
          ),
        ],
      ),
    );

    if (mounted && picked) {
      setState(() => _selectedArea = result);
      _loadPaidSummary();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final statsAsync = ref.watch(dashboardStatsProvider);

    final reportItems = [
      _ReportItem(
        ReportKind.today,
        l10n.todayReport,
        'இன்றைய வசூல், வாடிக்கையாளர் & ரசீது விபரம்',
        Icons.today,
        const Color(0xFF1E40AF),
      ),
      _ReportItem(
        ReportKind.week,
        l10n.weekReport,
        'இந்த வார மொத்த வசூல் & வாடிக்கையாளர் அறிக்கை',
        Icons.date_range,
        const Color(0xFF059669),
      ),
      _ReportItem(
        ReportKind.month,
        l10n.monthReport,
        'மாதாந்திர வசூல் & வாடிக்கையாளர் பட்டியல்',
        Icons.calendar_month,
        const Color(0xFF7C3AED),
      ),
      _ReportItem(
        ReportKind.collection,
        l10n.collectionReport,
        'தேர்ந்தெடுத்த நாள்களில் பணம் செலுத்தியோர் விபரம்',
        Icons.payments_outlined,
        const Color(0xFF0284C7),
      ),
      _ReportItem(
        ReportKind.outstanding,
        l10n.outstandingReport,
        'நிலுவையில் உள்ள மீதி கடன் வாடிக்கையாளர் விபரம்',
        Icons.warning_amber_rounded,
        const Color(0xFFDC2626),
      ),
      _ReportItem(
        ReportKind.area,
        l10n.areaReport,
        'ஏரியா வாரியான வசூல் & வாடிக்கையாளர் விபரம்',
        Icons.map_outlined,
        const Color(0xFFD97706),
      ),
      _ReportItem(
        ReportKind.finance,
        l10n.financeReport,
        'வரவு, செலவு & நிகர நிதி அறிக்கை',
        Icons.account_balance,
        const Color(0xFF0B192C),
      ),
    ];

    final allEntries = _paidSummary?.entries ?? const <PaymentReportEntry>[];
    final qLower = _searchQuery.trim().toLowerCase();
    final filteredEntries = qLower.isEmpty
        ? allEntries
        : allEntries
            .where(
              (e) =>
                  e.customerName.toLowerCase().contains(qLower) ||
                  e.customerPhone.toLowerCase().contains(qLower) ||
                  e.receiptNumber.toLowerCase().contains(qLower) ||
                  e.areaName.toLowerCase().contains(qLower),
            )
            .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF0B192C),
        foregroundColor: Colors.white,
        title: Text(
          l10n.reports,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        actions: [
          if (_exporting)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dashboardStatsProvider);
          await _loadPaidSummary();
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
          children: [
            // Live Summary Overview Card
            statsAsync.maybeWhen(
              data: (stats) => Container(
                padding: const EdgeInsets.all(16),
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
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'நிதி நிலை சுருக்கம் (Financial Snapshot)',
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'இன்றைய வசூல்',
                                style: TextStyle(
                                  color: Color(0xFFCBD5E1),
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 2),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  CurrencyFormatter.format(stats.todayCollection),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 32,
                          color: const Color(0x33FFFFFF),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'மொத்த நிலுவை',
                                style: TextStyle(
                                  color: Color(0xFFCBD5E1),
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 2),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  CurrencyFormatter.format(
                                    stats.outstandingAmount,
                                  ),
                                  style: const TextStyle(
                                    color: Color(0xFFFCA5A5),
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Divider(height: 1, color: Color(0x22FFFFFF)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            'நடப்பு கடன்கள்: ${stats.activeLoans}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'மொத்த வாடிக்கையாளர்கள்: ${stats.totalCustomers}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              orElse: () => const SizedBox.shrink(),
            ),

            const SizedBox(height: 16),

            // Filters Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.tune, size: 16, color: Color(0xFF1E40AF)),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'வடிகட்டிகள் (Report Filters)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0B192C),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Date Preset Chips
                  Row(
                    children: [
                      _buildPresetChip('இன்று', 'today'),
                      const SizedBox(width: 6),
                      _buildPresetChip('இந்த வாரம்', 'week'),
                      const SizedBox(width: 6),
                      _buildPresetChip('இந்த மாதம்', 'month'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Custom Date Range & Area Row
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: _pickFromDate,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFCBD5E1)),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today,
                                  size: 14,
                                  color: Color(0xFF64748B),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    _fromDate == null
                                        ? l10n.fromDate
                                        : DateFormatter.display(_fromDate!),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: InkWell(
                          onTap: _pickToDate,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFCBD5E1)),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.event,
                                  size: 14,
                                  color: Color(0xFF64748B),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    _toDate == null
                                        ? l10n.toDate
                                        : DateFormatter.display(_toDate!),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Area Selector Pill
                  InkWell(
                    onTap: _pickArea,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _selectedArea != null
                            ? const Color(0xFFEFF6FF)
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _selectedArea != null
                              ? const Color(0xFF1E40AF)
                              : const Color(0xFFCBD5E1),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 15,
                            color: _selectedArea != null
                                ? const Color(0xFF1E40AF)
                                : const Color(0xFF64748B),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _selectedArea == null
                                  ? 'ஏரியா: அனைத்தும் (All Areas)'
                                  : 'ஏரியா: ${_selectedArea!.name}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _selectedArea != null
                                    ? const Color(0xFF1E40AF)
                                    : const Color(0xFF334155),
                              ),
                            ),
                          ),
                          if (_selectedArea != null)
                            GestureDetector(
                              onTap: () {
                                setState(() => _selectedArea = null);
                                _loadPaidSummary();
                              },
                              child: const Icon(
                                Icons.close,
                                size: 16,
                                color: Color(0xFF1E40AF),
                              ),
                            )
                          else
                            const Icon(
                              Icons.arrow_drop_down,
                              size: 18,
                              color: Color(0xFF64748B),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Live Paid Customers Ledger Preview Section
            Row(
              children: [
                const Icon(
                  Icons.people_alt_outlined,
                  size: 18,
                  color: Color(0xFF059669),
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'பணம் செலுத்திய வாடிக்கையாளர்கள் (Paid Customers)',
                    maxLines: 2,
                    softWrap: true,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0B192C),
                    ),
                  ),
                ),
                if (_paidSummary != null) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Text(
                      '${_paidSummary!.uniqueCustomersCount} நபர் • ${CurrencyFormatter.format(_paidSummary!.grandTotal)}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF059669),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),

            if (allEntries.isNotEmpty) ...[
              VoiceSearchField(
                controller: _searchController,
                sessionKey: 'reports_paid_search',
                height: 42,
                fillColor: Colors.white,
                hintText: 'பெயர் / ரசீது தேடுங்கள் (Voice Search)...',
                onChanged: (v) => setState(() => _searchQuery = v),
              ),
              const SizedBox(height: 8),
            ],

            if (_loadingPaid)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (filteredEntries.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  allEntries.isEmpty
                      ? 'தேர்ந்தெடுத்த நாள்களில் வசூல் பதிவுகள் இல்லை\n(No payments recorded for this period)'
                      : 'தேடலுக்கு பொருந்தும் பதிவுகள் இல்லை',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
              )
            else ...[
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    ...filteredEntries.take(8).map((entry) {
                      return InkWell(
                        onTap: () =>
                            context.push('/receipt/${entry.collectionId}'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: Color(0xFFF1F5F9)),
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: const Color(0xFFECFDF5),
                                child: Text(
                                  entry.customerName.isNotEmpty
                                      ? entry.customerName[0].toUpperCase()
                                      : 'C',
                                  style: const TextStyle(
                                    color: Color(0xFF059669),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      entry.customerName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                        color: Color(0xFF0B192C),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${entry.receiptNumber} • ${entry.areaName} • ${DateFormatter.displayWithTime(entry.collectionDate)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    CurrencyFormatter.format(entry.totalPaid),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                      color: Color(0xFF059669),
                                    ),
                                  ),
                                  Text(
                                    'மீதி: ${CurrencyFormatter.format(entry.remainingBalance)}',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    if (filteredEntries.length > 8)
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: TextButton.icon(
                          onPressed: () =>
                              _showAllPaidSheet(context, filteredEntries),
                          icon: const Icon(Icons.list_alt, size: 16),
                          label: Text(
                            'அனைத்தும் பார்க்க (${filteredEntries.length} பதிவுகள்)',
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 18),

            const Row(
              children: [
                Icon(
                  Icons.file_download_outlined,
                  size: 18,
                  color: Color(0xFF0B192C),
                ),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'அறிக்கைகள் பதிவிறக்கம் (Export Reports)',
                    style: TextStyle(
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

            // Report Export Cards
            ...reportItems.map((item) {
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: item.color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(item.icon, size: 20, color: item.color),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0B192C),
                                ),
                              ),
                              Text(
                                item.subtitle,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    const SizedBox(height: 8),
                    // Direct 1-Tap Export Pills
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _buildExportPill(
                            label: 'PDF',
                            icon: Icons.picture_as_pdf,
                            color: const Color(0xFFDC2626),
                            onTap: () => _export(context, item, 'pdf'),
                          ),
                          _buildExportPill(
                            label: 'Excel',
                            icon: Icons.table_chart,
                            color: const Color(0xFF059669),
                            onTap: () => _export(context, item, 'excel'),
                          ),
                          _buildExportPill(
                            label: 'CSV',
                            icon: Icons.feed_outlined,
                            color: const Color(0xFF1E40AF),
                            onTap: () => _export(context, item, 'csv'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Future<void> _showAllPaidSheet(
    BuildContext context,
    List<PaymentReportEntry> entries,
  ) async {
    await ResponsiveBottomSheet.show<void>(
      context: context,
      title: 'பணம் செலுத்தியோர் (${entries.length})',
      titleIcon: Icons.receipt_long,
      titleIconColor: const Color(0xFF059669),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: entries.map((entry) {
          return ListTile(
            title: Text(
              entry.customerName,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            subtitle: Text(
              '${entry.receiptNumber} • ${entry.areaName} • ${entry.loanNumber}\n'
              '${DateFormatter.displayWithTime(entry.collectionDate)}',
              style: const TextStyle(fontSize: 11),
            ),
            isThreeLine: true,
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  CurrencyFormatter.format(entry.totalPaid),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF059669),
                  ),
                ),
                Text(
                  'மீதி: ${CurrencyFormatter.format(entry.remainingBalance)}',
                  style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                ),
              ],
            ),
            onTap: () {
              Navigator.pop(ctx);
              context.push('/receipt/${entry.collectionId}');
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPresetChip(String label, String key) {
    final isSel = _activePreset == key;
    return Expanded(
      child: InkWell(
        onTap: () => _applyPreset(key),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSel ? const Color(0xFF1E40AF) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color:
                  isSel ? const Color(0xFF1E40AF) : const Color(0xFFCBD5E1),
            ),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
              color: isSel ? Colors.white : const Color(0xFF334155),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExportPill({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: _exporting ? null : onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _export(
    BuildContext context,
    _ReportItem item,
    String format,
  ) async {
    if (_exporting) return;
    setState(() => _exporting = true);

    try {
      final now = DateTime.now();
      final report = await ref.read(reportDataServiceProvider).buildExportReport(
            kind: item.kind,
            title: item.title,
            fromDate: _fromDate ?? DateTime(now.year, now.month, 1),
            toDate: _toDate ?? now,
            selectedArea: _selectedArea,
          );

      final export = ref.read(exportServiceProvider);
      String? path;
      switch (format) {
        case 'pdf':
          path = (await export.exportPdf(report)).filePath;
        case 'excel':
          path = (await export.exportExcel(report)).filePath;
        case 'csv':
          path = (await export.exportCsv(report)).filePath;
      }

      if (context.mounted && path != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('பதிவிறக்கம் செய்யப்பட்டது: ${item.title} ($format)'),
            backgroundColor: const Color(0xFF059669),
            action: SnackBarAction(
              label: 'பகிர் (Share)',
              textColor: Colors.white,
              onPressed: () {
                Share.shareXFiles([XFile(path!)]);
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('அறிக்கை பிழை (Export failed): $e'),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }
}

class _ReportItem {
  const _ReportItem(
    this.kind,
    this.title,
    this.subtitle,
    this.icon,
    this.color,
  );
  final ReportKind kind;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
}
