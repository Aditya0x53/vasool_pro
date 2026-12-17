import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/widgets/responsive_bottom_sheet.dart';
import 'package:vasool_pro/core/widgets/voice_search_field.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/data/models/area_model.dart';
import 'package:vasool_pro/features/auth/providers/auth_provider.dart';

final customersListProvider = FutureProvider.autoDispose((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user != null && !user.isAdmin) {
    return ref.read(customerRepositoryProvider).filterByCollector(user.id);
  }
  return ref.read(customerRepositoryProvider).getAll();
});

final areasListProvider = FutureProvider.autoDispose<List<AreaModel>>((ref) async {
  return ref.read(areaRepositoryProvider).getAll();
});

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _selectedAreaId;
  int? _selectedDay; // 1-7 or null for All

  static const _dayShortNames = ['அனைத்தும்', 'திங்கள்', 'செவ்வாய்', 'புதன்', 'வியாழன்', 'வெள்ளி', 'சனி', 'ஞாயிறு'];
  static const _shopIcons = ['🏪', '☕', '🥬', '🧵', '🛒', '✂️', '🔨', '🍛'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _getShopIcon(String id) {
    final idx = id.hashCode.abs() % _shopIcons.length;
    return _shopIcons[idx];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final customersAsync = ref.watch(customersListProvider);
    final areasAsync = ref.watch(areasListProvider);
    final isAdmin = ref.watch(currentUserProvider)?.isAdmin ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF0B192C),
        foregroundColor: Colors.white,
        title: Text(
          l10n.customers,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: l10n.areaManagement,
            onPressed: () => context.push('/areas'),
            icon: const Icon(Icons.map_outlined, color: Colors.white),
          ),
          if (isAdmin)
            IconButton(
              tooltip: l10n.newCustomer,
              onPressed: () => context.push('/customers/new'),
              icon: const Icon(Icons.person_add_alt_1, color: Colors.white),
            ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter Header Container
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                // Search Bar with Voice Typing
                VoiceSearchField(
                  controller: _searchController,
                  sessionKey: 'customers_search',
                  hintText:
                      '${l10n.search} (${l10n.customerName} / ${l10n.phone})...',
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: 10),
                // Area & Day Filters Row
                Row(
                  children: [
                    // Area Filter Pill
                    Expanded(
                      child: areasAsync.maybeWhen(
                        data: (areas) {
                          final selectedArea = areas.where((a) => a.id == _selectedAreaId).firstOrNull;
                          return InkWell(
                            onTap: () => _showAreaSheet(context, areas),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              height: 38,
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: _selectedAreaId != null ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: _selectedAreaId != null ? const Color(0xFF1E40AF) : const Color(0xFFCBD5E1),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    size: 15,
                                    color: _selectedAreaId != null ? const Color(0xFF1E40AF) : const Color(0xFF64748B),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      selectedArea != null ? selectedArea.name : 'அனைத்து ஏரியா (All)',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: _selectedAreaId != null ? const Color(0xFF1E40AF) : const Color(0xFF334155),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (_selectedAreaId != null)
                                    GestureDetector(
                                      onTap: () => setState(() => _selectedAreaId = null),
                                      child: const Icon(Icons.close, size: 14, color: Color(0xFF1E40AF)),
                                    )
                                  else
                                    const Icon(Icons.arrow_drop_down, size: 18, color: Color(0xFF64748B)),
                                ],
                              ),
                            ),
                          );
                        },
                        orElse: () => const SizedBox.shrink(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Day Selector Button
                    InkWell(
                      onTap: () => _showDaySheet(context),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        height: 38,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: _selectedDay != null ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _selectedDay != null ? const Color(0xFF1E40AF) : const Color(0xFFCBD5E1),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 14,
                              color: _selectedDay != null ? const Color(0xFF1E40AF) : const Color(0xFF64748B),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _selectedDay == null ? 'அனைத்து நாட்கள்' : _dayShortNames[_selectedDay!],
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _selectedDay != null ? const Color(0xFF1E40AF) : const Color(0xFF334155),
                              ),
                            ),
                            const SizedBox(width: 4),
                            if (_selectedDay != null)
                              GestureDetector(
                                onTap: () => setState(() => _selectedDay = null),
                                child: const Icon(Icons.close, size: 14, color: Color(0xFF1E40AF)),
                              )
                            else
                              const Icon(Icons.arrow_drop_down, size: 18, color: Color(0xFF64748B)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Customer List
          Expanded(
            child: customersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (customers) {
                // Apply filters
                var filtered = customers;

                if (_selectedAreaId != null) {
                  filtered = filtered.where((c) => c.areaId == _selectedAreaId).toList();
                }

                if (_selectedDay != null) {
                  filtered = filtered.where((c) => c.collectionDay == _selectedDay).toList();
                }

                if (_query.trim().isNotEmpty) {
                  final q = _query.trim().toLowerCase();
                  filtered = filtered.where((c) {
                    final nameMatch = c.name.toLowerCase().contains(q);
                    final phoneMatch = c.phone.contains(q);
                    final addressMatch = c.address?.toLowerCase().contains(q) ?? false;
                    return nameMatch || phoneMatch || addressMatch;
                  }).toList();
                }

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.people_outline, size: 54, color: Color(0xFFCBD5E1)),
                        const SizedBox(height: 12),
                        Text(
                          l10n.noData,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'வாடிக்கையாளர்கள் எதுவும் காணப்படவில்லை',
                          style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(customersListProvider),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                    itemCount: filtered.length + 1,
                    itemBuilder: (context, i) {
                      if (i == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10, left: 2, right: 2),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'மொத்த வாடிக்கையாளர்கள்: ${filtered.length}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF475569),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.sort, size: 16, color: Color(0xFF64748B)),
                              const SizedBox(width: 4),
                              const Text(
                                'வரிசைப்படி',
                                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                              ),
                            ],
                          ),
                        );
                      }

                      final c = filtered[i - 1];
                      final shopIcon = _getShopIcon(c.id);
                      final dayName = (c.collectionDay >= 1 && c.collectionDay <= 7)
                          ? _dayShortNames[c.collectionDay]
                          : '';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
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
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => context.push('/customers/${c.id}'),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Top Row: Avatar + Name + Badges + Profile Arrow
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Shop Avatar
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEFF6FF),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: const Color(0xFFBFDBFE)),
                                        ),
                                        child: Center(
                                          child: c.photoPath != null && File(c.photoPath!).existsSync()
                                              ? ClipRRect(
                                                  borderRadius: BorderRadius.circular(11),
                                                  child: Image.file(
                                                    File(c.photoPath!),
                                                    width: 44,
                                                    height: 44,
                                                    fit: BoxFit.cover,
                                                  ),
                                                )
                                              : Text(shopIcon, style: const TextStyle(fontSize: 22)),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      // Name & Sequence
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
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.w700,
                                                      color: Color(0xFF0B192C),
                                                    ),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                if (c.stopOrder > 0)
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: const Color(0xFFF1F5F9),
                                                      borderRadius: BorderRadius.circular(6),
                                                    ),
                                                    child: Text(
                                                      '#${c.stopOrder}',
                                                      style: const TextStyle(
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.w600,
                                                        color: Color(0xFF475569),
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(height: 3),
                                            // Badges (Day + Phone)
                                            Row(
                                              children: [
                                                if (dayName.isNotEmpty) ...[
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: const Color(0xFFEFF6FF),
                                                      borderRadius: BorderRadius.circular(6),
                                                    ),
                                                    child: Text(
                                                      dayName,
                                                      style: const TextStyle(
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.w600,
                                                        color: Color(0xFF1E40AF),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                ],
                                                Text(
                                                  c.phone,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Color(0xFF64748B),
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(
                                        Icons.chevron_right,
                                        color: Color(0xFF94A3B8),
                                        size: 20,
                                      ),
                                    ],
                                  ),

                                  if (c.address != null && c.address!.trim().isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(Icons.location_on_outlined, size: 13, color: Color(0xFF94A3B8)),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            c.address!,
                                            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],

                                  const SizedBox(height: 12),
                                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
                                  const SizedBox(height: 10),

                                  // Bottom Direct Action Bar (Call, WhatsApp, New Loan)
                                  Row(
                                    children: [
                                      // Call Button
                                      IconButton.filledTonal(
                                        style: IconButton.styleFrom(
                                          backgroundColor: const Color(0xFFECFDF5),
                                          foregroundColor: const Color(0xFF059669),
                                          minimumSize: const Size(36, 36),
                                          padding: EdgeInsets.zero,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                            side: const BorderSide(color: Color(0xFFA7F3D0)),
                                          ),
                                        ),
                                        icon: const Icon(Icons.call, size: 16),
                                        tooltip: 'அழைக்க (Call)',
                                        onPressed: () => launchUrl(Uri.parse('tel:${c.phone}')),
                                      ),
                                      const SizedBox(width: 8),
                                      // WhatsApp Button
                                      IconButton.filledTonal(
                                        style: IconButton.styleFrom(
                                          backgroundColor: const Color(0xFFF0FDF4),
                                          foregroundColor: const Color(0xFF16A34A),
                                          minimumSize: const Size(36, 36),
                                          padding: EdgeInsets.zero,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                            side: const BorderSide(color: Color(0xFFBBF7D0)),
                                          ),
                                        ),
                                        icon: const Icon(Icons.chat_bubble_outline, size: 16),
                                        tooltip: 'வாட்ஸ்அப் (WhatsApp)',
                                        onPressed: () => launchUrl(Uri.parse('https://wa.me/91${c.phone}')),
                                      ),
                                      const Spacer(),
                                      // New Loan Action
                                      FilledButton.icon(
                                        style: FilledButton.styleFrom(
                                          backgroundColor: const Color(0xFFEFF6FF),
                                          foregroundColor: const Color(0xFF1E40AF),
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                            side: const BorderSide(color: Color(0xFFBFDBFE)),
                                          ),
                                        ),
                                        icon: const Icon(Icons.add_card, size: 15),
                                        label: const Text(
                                          '+ கடன் (Loan)',
                                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                        ),
                                        onPressed: () => context.push('/loans/new?customerId=${c.id}'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF1E40AF),
        foregroundColor: Colors.white,
        elevation: 3,
        onPressed: () => context.push('/customers/new'),
        icon: const Icon(Icons.person_add),
        label: const Text(
          'புதிய வாடிக்கையாளர்',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
      ),
    );
  }

  void _showAreaSheet(BuildContext context, List<AreaModel> areas) {
    ResponsiveBottomSheet.show(
      context: context,
      title: 'ஏரியா தேர்வு செய் (Select Area)',
      titleIcon: Icons.location_on,
      titleIconColor: const Color(0xFF1E40AF),
      actionButton: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1E40AF),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        icon: const Icon(Icons.add, size: 18),
        label: const Text(
          'புதிய ஏரியா சேர்க்க (Add Area)',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        onPressed: () {
          Navigator.pop(context);
          context.push('/areas');
        },
      ),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.all_inclusive, color: Color(0xFF1E40AF)),
            title: const Text('அனைத்து ஏரியா (All Areas)'),
            trailing: _selectedAreaId == null
                ? const Icon(Icons.check, color: Color(0xFF1E40AF))
                : null,
            onTap: () {
              setState(() => _selectedAreaId = null);
              Navigator.pop(ctx);
            },
          ),
          ...areas.map((a) {
            final isSel = a.id == _selectedAreaId;
            return ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: Text(a.name),
              trailing: isSel ? const Icon(Icons.check, color: Color(0xFF1E40AF)) : null,
              onTap: () {
                setState(() => _selectedAreaId = a.id);
                Navigator.pop(ctx);
              },
            );
          }),
        ],
      ),
    );
  }

  void _showDaySheet(BuildContext context) {
    ResponsiveBottomSheet.show(
      context: context,
      title: 'வசூல் நாள் (Collection Day)',
      titleIcon: Icons.calendar_month,
      titleIconColor: const Color(0xFF1E40AF),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: const Text('அனைத்து நாட்கள் (All Days)'),
            trailing: _selectedDay == null
                ? const Icon(Icons.check, color: Color(0xFF1E40AF))
                : null,
            onTap: () {
              setState(() => _selectedDay = null);
              Navigator.pop(ctx);
            },
          ),
          ...List.generate(7, (idx) {
            final dayNum = idx + 1;
            final isSel = _selectedDay == dayNum;
            return ListTile(
              title: Text('${_dayShortNames[dayNum]} (Day $dayNum)'),
              trailing: isSel ? const Icon(Icons.check, color: Color(0xFF1E40AF)) : null,
              onTap: () {
                setState(() => _selectedDay = dayNum);
                Navigator.pop(ctx);
              },
            );
          }),
        ],
      ),
    );
  }
}
