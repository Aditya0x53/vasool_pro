import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/core/utils/formatters.dart';
import 'package:vasool_pro/core/widgets/responsive_bottom_sheet.dart';
import 'package:vasool_pro/core/widgets/responsive_dialog.dart';
import 'package:vasool_pro/core/widgets/voice_search_field.dart';
import 'package:vasool_pro/data/models/collection_model.dart';
import 'package:vasool_pro/data/models/customer_model.dart';
import 'package:vasool_pro/data/models/loan_model.dart';
import 'package:vasool_pro/features/auth/providers/auth_provider.dart';
import 'package:vasool_pro/features/collection/presentation/revoke_collection_dialog.dart';
import 'package:vasool_pro/features/dashboard/presentation/dashboard_screen.dart';

final collectionsProvider = FutureProvider.autoDispose((ref) async {
  return ref.read(collectionRepositoryProvider).getAll();
});

class RouteBorrowerItem {
  final CustomerModel customer;
  final LoanModel? loan;
  final CollectionModel? todayCollection;
  final String? areaName;

  const RouteBorrowerItem({
    required this.customer,
    this.loan,
    this.todayCollection,
    this.areaName,
  });
}

class CollectionScreen extends ConsumerStatefulWidget {
  const CollectionScreen({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  ConsumerState<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends ConsumerState<CollectionScreen> {
  int _selectedDay = DateTime.now().weekday; // 1=Mon ... 7=Sun, 0=All
  String? _selectedAreaId;
  int _selectedTab = 0; // 0: Route Schedule, 1: Today's Receipts
  bool _loading = true;
  final _routeSearchController = TextEditingController();
  String _routeSearchQuery = '';

  List<RouteBorrowerItem> _routeItems = [];
  List<CollectionModel> _todayCollections = [];
  Map<String, String> _areaNames = {};

  static const _weekDays = [
    MapEntry(1, 'திங்கள் (Mon)'),
    MapEntry(2, 'செவ்வாய் (Tue)'),
    MapEntry(3, 'புதன் (Wed)'),
    MapEntry(4, 'வியாழன் (Thu)'),
    MapEntry(5, 'வெள்ளி (Fri)'),
    MapEntry(6, 'சனி (Sat)'),
    MapEntry(7, 'ஞாயிறு (Sun)'),
    MapEntry(0, 'அனைத்தும் (All)'),
  ];

  static const _shortWeekDays = [
    MapEntry(1, 'தி\nMon'),
    MapEntry(2, 'செ\nTue'),
    MapEntry(3, 'பு\nWed'),
    MapEntry(4, 'வி\nThu'),
    MapEntry(5, 'வெ\nFri'),
    MapEntry(6, 'ச\nSat'),
    MapEntry(7, 'ஞ\nSun'),
    MapEntry(0, 'முழு\nAll'),
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _routeSearchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final areaRepo = ref.read(areaRepositoryProvider);
      final customerRepo = ref.read(customerRepositoryProvider);
      final loanRepo = ref.read(loanRepositoryProvider);
      final collectionRepo = ref.read(collectionRepositoryProvider);

      final allAreas = await areaRepo.getAll();
      _areaNames = {for (final a in allAreas) a.id: a.name};

      final customers = await customerRepo.filter(
        collectionDay: _selectedDay == 0 ? null : _selectedDay,
        areaId: _selectedAreaId,
      );

      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final todayEnd = todayStart.add(const Duration(days: 1));

      final todayCols = await collectionRepo.getByDateRange(
        start: todayStart,
        end: todayEnd,
        includeRevoked: true,
      );
      _todayCollections = todayCols;

      final items = <RouteBorrowerItem>[];
      for (final c in customers) {
        final loans = await loanRepo.getByCustomer(c.id);
        final activeLoan = loans.where((l) => !l.isClosed).firstOrNull;

        final todayPaid = todayCols
            .where((col) => col.customerId == c.id && !col.isRevoked)
            .firstOrNull;

        items.add(
          RouteBorrowerItem(
            customer: c,
            loan: activeLoan,
            todayCollection: todayPaid,
            areaName: c.areaId != null ? _areaNames[c.areaId!] : null,
          ),
        );
      }

      items.sort((a, b) => a.customer.stopOrder.compareTo(b.customer.stopOrder));
      _routeItems = items;
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _makePhoneCall(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _openWhatsApp(String phone, String name) async {
    final cleaned = phone.replaceAll(RegExp(r'\D'), '');
    final fullNumber = cleaned.length == 10 ? '91$cleaned' : cleaned;
    final uri = Uri.parse(
      'https://wa.me/$fullNumber?text=${Uri.encodeComponent('வணக்கம் $name, இன்றைய வசூல் தொடர்பாக தொடர்புகொள்கிறேன்.')}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  IconData _getShopIcon(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('டீ') || lower.contains('காபி') || lower.contains('tea') || lower.contains('coffee')) {
      return Icons.coffee_outlined;
    }
    if (lower.contains('காய்') || lower.contains('பழ') || lower.contains('veg') || lower.contains('fruit')) {
      return Icons.eco_outlined;
    }
    if (lower.contains('துணி') || lower.contains('டெக்ஸ்') || lower.contains('cloth') || lower.contains('tailor')) {
      return Icons.checkroom_outlined;
    }
    if (lower.contains('ஹோட்டல்') || lower.contains('உணவகம்') || lower.contains('hotel') || lower.contains('food')) {
      return Icons.restaurant_outlined;
    }
    return Icons.storefront_outlined;
  }

  Future<void> _showAreaPickerModal() async {
    final areaRepo = ref.read(areaRepositoryProvider);
    final allAreas = await areaRepo.getAll();

    if (!mounted) return;

    await ResponsiveBottomSheet.show(
      context: context,
      title: 'வசூல் பகுதி (Select Area)',
      titleIcon: Icons.location_on,
      titleIconColor: AppColors.primary,
      actionButton: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1E40AF),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        icon: const Icon(Icons.add_location_alt_outlined, size: 18),
        label: const Text(
          '+ புதிய பகுதி சேர்க்க (Add Area)',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        onPressed: () {
          Navigator.pop(context);
          _showQuickAddAreaDialog();
        },
      ),
      secondaryAction: IconButton.filledTonal(
        tooltip: 'பகுதி மேலாண்மை (Manage Areas)',
        icon: const Icon(Icons.settings_outlined),
        onPressed: () {
          Navigator.pop(context);
          context.push('/areas');
        },
      ),
      builder: (ctx) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.apps, color: AppColors.primary),
              title: const Text('அனைத்து இடங்கள் (All Areas)'),
              trailing: _selectedAreaId == null
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () {
                setState(() => _selectedAreaId = null);
                Navigator.pop(ctx);
                _loadData();
              },
            ),
            ...allAreas.map((area) {
              final isSel = _selectedAreaId == area.id;
              final count = _routeItems.where((i) => i.customer.areaId == area.id).length;
              return ListTile(
                leading: const Icon(Icons.storefront_outlined),
                title: Text(area.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('பாதை வரிசை: ${area.routeOrder} • $count வாடிக்கையாளர்கள்'),
                trailing: isSel
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  setState(() => _selectedAreaId = area.id);
                  Navigator.pop(ctx);
                  _loadData();
                },
              );
            }),
          ],
        );
      },
    );
  }

  Future<void> _showQuickAddAreaDialog() async {
    final nameController = TextEditingController();
    int collectionDay = _selectedDay == 0 ? 1 : _selectedDay;

    await ResponsiveDialog.show(
      context: context,
      title: 'புதிய பகுதி சேர்க்க (New Area)',
      titleIcon: Icons.add_location_alt,
      titleIconColor: const Color(0xFF1E40AF),
      content: StatefulBuilder(
        builder: (ctx, setDialogState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('பகுதி / தெரு பெயர் (Area Name):', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: nameController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'எ.கா: மேலத்தெரு, காந்தி நகர்...',
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 14),
            const Text('வழக்கமான வசூல் நாள் (Collection Day):', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            DropdownButtonFormField<int>(
              initialValue: collectionDay,
              isExpanded: true,
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              items: _weekDays
                  .where((d) => d.key != 0)
                  .map((d) => DropdownMenuItem(
                        value: d.key,
                        child: Text(d.value, overflow: TextOverflow.ellipsis),
                      ),)
                  .toList(),
              onChanged: (v) {
                if (v != null) setDialogState(() => collectionDay = v);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('ரத்து (Cancel)'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF1E40AF)),
          onPressed: () async {
            final name = nameController.text.trim();
            if (name.isEmpty) return;

            final repo = ref.read(areaRepositoryProvider);
            final newArea = await repo.create(
              name: name,
              collectionDay: collectionDay,
            );

            if (mounted) {
              setState(() {
                _selectedDay = collectionDay;
                _selectedAreaId = newArea.id;
              });
              _loadData();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('புதிய பகுதி சேர்க்கப்பட்டது: $name'),
                  backgroundColor: const Color(0xFF059669),
                ),
              );
            }
            if (mounted) Navigator.pop(context);
          },
          child: const Text('சேமி (Save)'),
        ),
      ],
    );
  }

  Future<void> _showMoveDayDialog(CustomerModel customer) async {
    int targetDay = customer.collectionDay;
    final updated = await ResponsiveDialog.show<bool>(
      context: context,
      title: 'நாள் மாற்று (Move Day)',
      titleIcon: Icons.calendar_month,
      titleIconColor: const Color(0xFF1E40AF),
      content: StatefulBuilder(
        builder: (ctx, setDialogState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'வாடிக்கையாளர்: ${customer.name}',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            const Text(
              'புதிய வசூல் நாளை தேர்ந்தெடுக்கவும்:',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              initialValue: targetDay,
              isExpanded: true,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: _weekDays
                  .where((d) => d.key != 0)
                  .map(
                    (d) => DropdownMenuItem(
                      value: d.key,
                      child: Text(
                        d.value,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setDialogState(() => targetDay = v);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('ரத்து'),
        ),
        FilledButton(
          onPressed: () async {
            await ref.read(customerRepositoryProvider).update(
                  customer.copyWith(collectionDay: targetDay),
                );
            if (mounted) Navigator.pop(context, true);
          },
          child: const Text('மாற்று'),
        ),
      ],
    );

    if (updated == true) {
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final todayWeekday = DateTime.now().weekday;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = ref.watch(currentUserProvider);

    final selectedAreaName = _selectedAreaId == null
        ? 'அனைத்து இடங்கள் (All)'
        : (_areaNames[_selectedAreaId] ?? 'பகுதி');
    final queryLower = _routeSearchQuery.trim().toLowerCase();
    final visibleRouteItems = queryLower.isEmpty
        ? _routeItems
        : _routeItems.where((item) {
            final c = item.customer;
            return c.name.toLowerCase().contains(queryLower) ||
                c.phone.toLowerCase().contains(queryLower) ||
                (c.fatherName?.toLowerCase().contains(queryLower) ?? false) ||
                (item.areaName?.toLowerCase().contains(queryLower) ?? false);
          }).toList();

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: widget.showAppBar
          ? AppBar(
              backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
              elevation: 0,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.appTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      letterSpacing: -0.3,
                    ),
                  ),
                  Text(
                    'கள வசூல் (Field Ledger)',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
              actions: [
                // Quick Search
                IconButton(
                  tooltip: 'தேடு (Search)',
                  onPressed: () => context.push('/search'),
                  icon: const Icon(Icons.search, size: 22),
                ),
                // 1-Tap Quick Pay Pill Action in Appbar
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.flash_on, size: 14),
                    label: const Text(
                      'வசூல்',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () => context.push('/quick-pay'),
                  ),
                ),
                // Profile & Settings Avatar Button
                IconButton(
                  tooltip: 'அமைப்புகள் (Settings)',
                  icon: CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                    child: Text(
                      user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : 'A',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  onPressed: () => context.push('/settings'),
                ),
                const SizedBox(width: 4),
              ],
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dashboardStatsProvider);
          ref.invalidate(collectionsProvider);
          await _loadData();
        },
        child: CustomScrollView(
          slivers: [
            // Anchor Header: Daily Collection Target Card
            if (widget.showAppBar)
              const SliverToBoxAdapter(
                child: DashboardScreen(compact: true),
              ),

            // Sleek Tab Switcher: Route vs Receipts
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedTab = 0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: _selectedTab == 0
                                  ? (isDark ? const Color(0xFF0F172A) : Colors.white)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(9),
                              boxShadow: _selectedTab == 0
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.06),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.route_outlined,
                                  size: 15,
                                  color: _selectedTab == 0 ? AppColors.primary : Colors.grey.shade600,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'வசூல் பாதை',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: _selectedTab == 0 ? FontWeight.bold : FontWeight.w600,
                                      color: _selectedTab == 0 ? AppColors.primary : Colors.grey.shade600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedTab = 1),
                          child: Container(
                            decoration: BoxDecoration(
                              color: _selectedTab == 1
                                  ? (isDark ? const Color(0xFF0F172A) : Colors.white)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(9),
                              boxShadow: _selectedTab == 1
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.06),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.receipt_long_outlined,
                                  size: 15,
                                  color: _selectedTab == 1 ? AppColors.primary : Colors.grey.shade600,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'ரசீதுகள் (${_todayCollections.length})',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: _selectedTab == 1 ? FontWeight.bold : FontWeight.w600,
                                      color: _selectedTab == 1 ? AppColors.primary : Colors.grey.shade600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            if (_selectedTab == 0) ...[
              // 7-Day Capsule Strip
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: SizedBox(
                    height: 58,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      itemCount: _shortWeekDays.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 6),
                      itemBuilder: (context, i) {
                        final day = _shortWeekDays[i];
                        final isSelected = _selectedDay == day.key;
                        final isToday = day.key == todayWeekday;

                        return InkWell(
                          onTap: () {
                            setState(() {
                              _selectedDay = day.key;
                              _selectedAreaId = null;
                            });
                            _loadData();
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 48,
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : (isDark ? const Color(0xFF1E293B) : Colors.white),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : (isToday
                                        ? AppColors.success
                                        : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0))),
                                width: isToday ? 1.5 : 1,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isToday)
                                  Container(
                                    width: 4,
                                    height: 4,
                                    margin: const EdgeInsets.only(bottom: 2),
                                    decoration: BoxDecoration(
                                      color: isSelected ? Colors.white : AppColors.success,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    day.value,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                      color: isSelected
                                          ? Colors.white
                                          : (isToday ? AppColors.success : (isDark ? Colors.white70 : const Color(0xFF334155))),
                                      height: 1.15,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),

              // Tactical Area Picker Pill & Borrower Counter
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          // Area Picker Pill (Takes available space safely with Expanded)
                          Expanded(
                            child: InkWell(
                              onTap: _showAreaPickerModal,
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: _selectedAreaId != null ? AppColors.primary : const Color(0xFFE2E8F0),
                                    width: 1.2,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.location_on,
                                      size: 14,
                                      color: _selectedAreaId != null ? AppColors.primary : Colors.grey.shade600,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        selectedAreaName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: _selectedAreaId != null ? AppColors.primary : const Color(0xFF334155),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(Icons.arrow_drop_down, size: 16, color: Colors.grey.shade600),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Count Badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            decoration: BoxDecoration(
                              color: (_selectedDay == todayWeekday
                                      ? AppColors.success
                                      : const Color(0xFF64748B))
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${visibleRouteItems.length} வாடிக்கையாளர்',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: _selectedDay == todayWeekday ? AppColors.success : const Color(0xFF475569),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      VoiceSearchField(
                        controller: _routeSearchController,
                        sessionKey: 'collection_route_search',
                        height: 42,
                        fillColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                        hintText: 'பெயர் / எண் தேடுங்கள் (Voice Search)...',
                        onChanged: (v) => setState(() => _routeSearchQuery = v),
                      ),
                    ],
                  ),
                ),
              ),

              // Route Borrowers List
              if (_loading)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (visibleRouteItems.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            queryLower.isNotEmpty
                                ? Icons.search_off
                                : Icons.route_outlined,
                            size: 48,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            queryLower.isNotEmpty
                                ? '"${_routeSearchQuery.trim()}" பொருந்தவில்லை\n(No matching borrowers found)'
                                : 'இந்த நாளில் வாடிக்கையாளர்கள் இல்லை\n(No borrowers on this day)',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.grey, fontSize: 13),
                          ),
                          const SizedBox(height: 16),
                          if (queryLower.isNotEmpty)
                            FilledButton.tonal(
                              onPressed: () {
                                _routeSearchController.clear();
                                setState(() => _routeSearchQuery = '');
                              },
                              child: const Text('தேடலை அழி (Clear Search)'),
                            )
                          else
                            FilledButton.tonal(
                              onPressed: () => context.push('/customers/new'),
                              child: const Text('+ புதிய வாடிக்கையாளர் சேர்க்க'),
                            ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = visibleRouteItems[index];
                        final c = item.customer;
                        final loan = item.loan;
                        final isPaid = item.todayCollection != null;
                        final shopIcon = _getShopIcon(c.name);

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: isPaid
                                  ? AppColors.success.withValues(alpha: 0.35)
                                  : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                              width: 1.2,
                            ),
                          ),
                          color: isDark ? const Color(0xFF1E293B) : Colors.white,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => context.push('/customers/${c.id}'),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Top line: Stop Order + Shop Icon + Name + (Paid Badge / Loan Balance)
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isPaid
                                              ? AppColors.success.withValues(alpha: 0.12)
                                              : (isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9)),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          c.stopOrder > 0
                                              ? '#${c.stopOrder}'
                                              : '#${index + 1}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 11,
                                            color: isPaid
                                                ? AppColors.success
                                                : const Color(0xFF475569),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Icon(shopIcon, size: 17, color: AppColors.primary),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          c.name,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15,
                                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      if (isPaid)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.success.withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.check_circle,
                                                size: 13,
                                                color: AppColors.success,
                                              ),
                                              SizedBox(width: 4),
                                              Text(
                                                'வசூலானது',
                                                style: TextStyle(
                                                  color: AppColors.success,
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      else if (loan != null)
                                        Text(
                                          'நிலுவை: ${CurrencyFormatter.format(loan.remainingAmount)}',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFFDC2626),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),

                                  // Subtitle: Area & Phone & Installment
                                  Row(
                                    children: [
                                      Text(
                                        item.areaName ?? 'No Area',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: isDark ? Colors.white60 : Colors.grey.shade600,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text('•', style: TextStyle(color: Colors.grey.shade400)),
                                      const SizedBox(width: 6),
                                      Text(
                                        c.phone,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isDark ? Colors.white60 : Colors.grey.shade600,
                                        ),
                                      ),
                                      if (loan != null) ...[
                                        const Spacer(),
                                        Text(
                                          'தவணை: ${CurrencyFormatter.format(loan.weeklyInstallment)}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Divider(
                                    height: 1,
                                    color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                                  ),
                                  const SizedBox(height: 8),

                                  // Action Bar Row with 44dp Touch Targets
                                  Row(
                                    children: [
                                      // Quick Call
                                      IconButton.filledTonal(
                                        style: IconButton.styleFrom(
                                          backgroundColor: AppColors.success.withValues(alpha: 0.12),
                                          foregroundColor: AppColors.success,
                                          minimumSize: const Size(36, 36),
                                          padding: EdgeInsets.zero,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                        ),
                                        icon: const Icon(Icons.phone, size: 16),
                                        tooltip: 'அழைக்க (Call)',
                                        onPressed: () => _makePhoneCall(c.phone),
                                      ),
                                      const SizedBox(width: 6),
                                      // WhatsApp
                                      IconButton.filledTonal(
                                        style: IconButton.styleFrom(
                                          backgroundColor: const Color(0xFF25D366).withValues(alpha: 0.12),
                                          foregroundColor: const Color(0xFF25D366),
                                          minimumSize: const Size(36, 36),
                                          padding: EdgeInsets.zero,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                        ),
                                        icon: const Icon(Icons.chat, size: 16),
                                        tooltip: 'வாட்ஸ்அப் (WhatsApp)',
                                        onPressed: () => _openWhatsApp(c.phone, c.name),
                                      ),
                                      const SizedBox(width: 6),
                                      // Move Day Button
                                      IconButton.filledTonal(
                                        style: IconButton.styleFrom(
                                          backgroundColor: const Color(0xFF64748B).withValues(alpha: 0.12),
                                          foregroundColor: const Color(0xFF64748B),
                                          minimumSize: const Size(36, 36),
                                          padding: EdgeInsets.zero,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                        ),
                                        icon: const Icon(Icons.calendar_month_outlined, size: 16),
                                        tooltip: 'நாள் மாற்று (Move Day)',
                                        onPressed: () => _showMoveDayDialog(c),
                                      ),
                                      const Spacer(),
                                      if (!isPaid && loan != null)
                                        FilledButton.icon(
                                          style: FilledButton.styleFrom(
                                            backgroundColor: AppColors.primary,
                                            visualDensity: VisualDensity.compact,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 8,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                          ),
                                          icon: const Icon(Icons.bolt, size: 16),
                                          label: const Text(
                                            'வசூல்',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                          onPressed: () => context.push(
                                            '/quick-pay?customerId=${c.id}&amount=${loan.weeklyInstallment}',
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      childCount: visibleRouteItems.length,
                    ),
                  ),
                ),
            ] else ...[
              // Tab 1: Today's Receipts & Revoke
              if (_todayCollections.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40, horizontal: 16),
                    child: Center(
                      child: Text(
                        'இன்று எந்த ரசீதும் பதிவாகவில்லை\n(No receipts recorded today)',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final c = _todayCollections[index];
                        final isRevoked = c.isRevoked;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: isRevoked
                                  ? AppColors.error.withValues(alpha: 0.3)
                                  : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                              width: 1.2,
                            ),
                          ),
                          color: isRevoked
                              ? (isDark ? Colors.red.withValues(alpha: 0.08) : const Color(0xFFFEF2F2))
                              : (isDark ? const Color(0xFF1E293B) : Colors.white),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: isRevoked
                                      ? AppColors.error.withValues(alpha: 0.15)
                                      : AppColors.success.withValues(alpha: 0.15),
                                  child: Icon(
                                    isRevoked ? Icons.cancel_outlined : Icons.receipt_long,
                                    size: 20,
                                    color: isRevoked ? AppColors.error : AppColors.success,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            CurrencyFormatter.format(c.amount),
                                            style: TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 16,
                                              decoration: isRevoked ? TextDecoration.lineThrough : null,
                                              color: isRevoked ? AppColors.error : (isDark ? Colors.white : const Color(0xFF0F172A)),
                                            ),
                                          ),
                                          if (isRevoked) ...[
                                            const SizedBox(width: 8),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: AppColors.error.withValues(alpha: 0.15),
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: const Text(
                                                'REVOKED',
                                                style: TextStyle(
                                                  color: AppColors.error,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${DateFormatter.formatTime(c.collectionDate)} • ரசீது: ${c.receiptNumber}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isDark ? Colors.white60 : Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (!isRevoked)
                                      IconButton(
                                        icon: const Icon(Icons.undo, color: AppColors.error, size: 20),
                                        tooltip: 'ரசீதை ரத்து செய் (Revoke)',
                                        onPressed: () async {
                                          final customer = await ref
                                              .read(customerRepositoryProvider)
                                              .getById(c.customerId);
                                          if (context.mounted) {
                                            await RevokeCollectionDialog.show(
                                              context,
                                              collection: c,
                                              customerName: customer?.name ?? 'Customer',
                                              onRevoked: () => _loadData(),
                                            );
                                          }
                                        },
                                      ),
                                    IconButton(
                                      icon: const Icon(Icons.receipt, color: AppColors.primary, size: 20),
                                      tooltip: 'ரசீது பார்க்க',
                                      onPressed: () => context.push('/receipt/${c.id}'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      childCount: _todayCollections.length,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
