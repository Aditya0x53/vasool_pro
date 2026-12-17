import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/widgets/restore_backup_sheet.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/core/services/settings_service.dart';
import 'package:vasool_pro/data/models/area_model.dart';
import 'package:vasool_pro/features/auth/providers/auth_provider.dart';

class AdminSignupScreen extends ConsumerStatefulWidget {
  const AdminSignupScreen({super.key});

  @override
  ConsumerState<AdminSignupScreen> createState() => _AdminSignupScreenState();
}

class _AdminSignupScreenState extends ConsumerState<AdminSignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _quickAreaController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _primaryAreaId;
  List<String> _servedAreaIds = [];
  bool _loading = true;
  List<AreaModel> _areas = [];

  static const _weekDays = [
    MapEntry(1, 'திங்கள் (Mon)'),
    MapEntry(2, 'செவ்வாய் (Tue)'),
    MapEntry(3, 'புதன் (Wed)'),
    MapEntry(4, 'வியாழன் (Thu)'),
    MapEntry(5, 'வெள்ளி (Fri)'),
    MapEntry(6, 'சனி (Sat)'),
    MapEntry(7, 'ஞாயிறு (Sun)'),
  ];

  @override
  void initState() {
    super.initState();
    _loadAreas();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _quickAreaController.dispose();
    super.dispose();
  }

  Future<void> _loadAreas() async {
    final areas = await ref.read(areaRepositoryProvider).getAll();
    if (mounted) {
      setState(() {
        _areas = areas;
        _loading = false;
        // If there's already areas but none selected, select the first one by default
        if (_servedAreaIds.isEmpty && areas.isNotEmpty) {
          _servedAreaIds = [areas.first.id];
          _primaryAreaId = areas.first.id;
        }
      });
    }
  }

  Future<void> _quickAddArea(String name, {int collectionDay = 1}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    final repo = ref.read(areaRepositoryProvider);
    final newArea = await repo.create(
      name: trimmed,
      collectionDay: collectionDay,
    );

    if (mounted) {
      setState(() {
        _areas.add(newArea);
        if (!_servedAreaIds.contains(newArea.id)) {
          _servedAreaIds.add(newArea.id);
        }
        _primaryAreaId ??= newArea.id;
        _quickAreaController.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('பகுதி "${newArea.name}" சேர்க்கப்பட்டது'),
          backgroundColor: AppColors.success,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _selectServiceAreas() async {
    // If no areas exist yet, prompt to add one
    if (_areas.isEmpty) {
      await _showAddAreaDialog();
      return;
    }

    final sel = Set<String>.from(_servedAreaIds);

    final selected = await showDialog<List<String>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            title: Row(
              children: [
                const Icon(Icons.location_on, color: AppColors.primary),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'வசூல் பகுதிகள் (Areas)',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setDialogState(() {
                      if (sel.length == _areas.length) {
                        sel.clear();
                      } else {
                        sel.addAll(_areas.map((a) => a.id));
                      }
                    });
                  },
                  child: Text(
                    sel.length == _areas.length ? 'அழிக்க' : 'அனைத்தும்',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ..._areas.map((area) {
                      final isChecked = sel.contains(area.id);
                      final dayLabel = _weekDays
                          .firstWhere(
                            (d) => d.key == area.collectionDay,
                            orElse: () => const MapEntry(1, 'திங்கள்'),
                          )
                          .value;

                      return CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          area.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          dayLabel,
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        ),
                        value: isChecked,
                        onChanged: (checked) {
                          setDialogState(() {
                            if (checked == true) {
                              sel.add(area.id);
                            } else {
                              sel.remove(area.id);
                            }
                          });
                        },
                      );
                    }),
                    const Divider(height: 24),
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.add_circle, color: AppColors.primary),
                      title: const Text(
                        '+ புதிய பகுதி சேர்க்க (Add New)',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onTap: () async {
                        Navigator.pop(ctx, sel.toList());
                        await _showAddAreaDialog();
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop<List<String>>(ctx, <String>[]),
                child: const Text('அழிக்க (Clear)'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                onPressed: () => Navigator.pop<List<String>>(ctx, sel.toList()),
                child: const Text('சரி (OK)'),
              ),
            ],
          );
        },
      ),
    );

    if (selected != null && mounted) {
      setState(() {
        _servedAreaIds = selected;
        if (_servedAreaIds.isNotEmpty) {
          if (_primaryAreaId == null || !_servedAreaIds.contains(_primaryAreaId)) {
            _primaryAreaId = _servedAreaIds.first;
          }
        } else {
          _primaryAreaId = null;
        }
      });
    }
  }

  Future<void> _showAddAreaDialog() async {
    final nameCtrl = TextEditingController();
    int selectedDay = 1;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('புதிய வசூல் பகுதி சேர்க்க'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'பகுதி பெயர் (Area Name)',
                  hintText: 'எ.கா. காந்தி மார்க்கெட்',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.storefront),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: selectedDay,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'வசூல் நாள் (Collection Day)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                items: _weekDays
                    .map(
                      (d) => DropdownMenuItem(
                        value: d.key,
                        child: Text(d.value),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => selectedDay = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('ரத்து'),
            ),
            FilledButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;
                Navigator.pop(ctx);
                await _quickAddArea(name, collectionDay: selectedDay);
              },
              child: const Text('சேர் (Add)'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (password != confirmPassword) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('கடவுச்சொற்கள் பொருந்தவில்லை (Passwords do not match)'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Auto-resolve primary area
    if (_servedAreaIds.isNotEmpty) {
      _primaryAreaId ??= _servedAreaIds.first;
    }

    // If still no area, create a default area seamlessly so user is never blocked
    if (_primaryAreaId == null || _servedAreaIds.isEmpty) {
      final repo = ref.read(areaRepositoryProvider);
      final defaultArea = await repo.create(
        name: 'முதன்மை பகுதி (Main Area)',
        collectionDay: DateTime.now().weekday,
      );
      _primaryAreaId = defaultArea.id;
      _servedAreaIds = [defaultArea.id];
      _areas.add(defaultArea);
    }

    final auth = ref.read(authProvider.notifier);
    final success = await auth.createUser(
      username: username,
      password: password,
      name: name,
      phone: phone.isEmpty ? null : phone,
      role: UserRole.admin,
      areaId: _primaryAreaId,
      servedAreas: _servedAreaIds,
    );

    if (!mounted) return;

    if (success) {
      final loginOk = await auth.login(username, password);
      if (!mounted) return;
      if (loginOk) {
        await ref.read(settingsProvider.notifier).setHasSeenOnboarding(true);
        if (!mounted) return;
        context.go('/home');
      } else {
        context.go('/login');
      }
    } else {
      final error = ref.read(authProvider).error ?? 'கணக்கு உருவாக்குவதில் பிழை ஏற்பட்டது';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final auth = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(l10n.createAccount),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/login'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.admin_panel_settings_rounded,
                          size: 36,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.appTitle,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'நிர்வாகி கணக்கு அமைவு (Admin Setup)',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Personal & Login Details Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'நிர்வாகி விவரங்கள் (Admin Details)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: '${l10n.customerName} *',
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? l10n.customerName : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: l10n.phone,
                          prefixIcon: const Icon(Icons.phone_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _usernameController,
                        decoration: InputDecoration(
                          labelText: '${l10n.username} *',
                          prefixIcon: const Icon(Icons.badge_outlined),
                        ),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? l10n.username : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: '${l10n.password} *',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_off : Icons.visibility,
                            ),
                            onPressed: () =>
                                setState(() => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                        validator: (v) =>
                            v == null || v.length < 6 ? 'குறைந்தது 6 எழுத்துக்கள்' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: _obscureConfirmPassword,
                        decoration: InputDecoration(
                          labelText: 'கடவுச்சொல் உறுதிப்படுத்தல் *',
                          prefixIcon: const Icon(Icons.lock_reset),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () => setState(
                              () => _obscureConfirmPassword = !_obscureConfirmPassword,
                            ),
                          ),
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'கடவுச்சொல் தேவை' : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Area Selection & Quick Add Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.location_on, color: AppColors.primary, size: 20),
                          const SizedBox(width: 6),
                          const Expanded(
                            child: Text(
                              'வசூல் பகுதிகள் (Collection Areas)',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF334155),
                              ),
                            ),
                          ),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                            ),
                            icon: const Icon(Icons.checklist, size: 16),
                            label: const Text('பட்டியல்'),
                            onPressed: _selectServiceAreas,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'நீங்கள் வசூல் செய்யும் பகுதிகளைத் தேர்ந்தெடுக்கவும் அல்லது சேர்க்கவும்:',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 12),

                      // If areas exist, show interactive chips
                      if (_loading)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      else if (_areas.isNotEmpty) ...[
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _areas.map((area) {
                            final isSelected = _servedAreaIds.contains(area.id);
                            return FilterChip(
                              selected: isSelected,
                              showCheckmark: true,
                              avatar: isSelected
                                  ? null
                                  : const Icon(Icons.storefront, size: 16),
                              label: Text(area.name),
                              selectedColor: AppColors.primary.withValues(alpha: 0.15),
                              labelStyle: TextStyle(
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                color: isSelected ? AppColors.primary : const Color(0xFF334155),
                              ),
                              onSelected: (checked) {
                                setState(() {
                                  if (checked) {
                                    _servedAreaIds.add(area.id);
                                    _primaryAreaId ??= area.id;
                                  } else {
                                    _servedAreaIds.remove(area.id);
                                    if (_primaryAreaId == area.id) {
                                      _primaryAreaId =
                                          _servedAreaIds.isNotEmpty ? _servedAreaIds.first : null;
                                    }
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Inline Quick-Add Area Field
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _quickAreaController,
                              decoration: InputDecoration(
                                isDense: true,
                                hintText: 'புதிய பகுதி பெயர் (எ.கா. காந்தி மார்க்கெட்)',
                                hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                                prefixIcon: const Icon(Icons.add_location_alt_outlined, size: 20),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                              ),
                              onSubmitted: (val) {
                                if (val.trim().isNotEmpty) {
                                  _quickAddArea(val);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton.tonal(
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            ),
                            onPressed: () {
                              if (_quickAreaController.text.trim().isNotEmpty) {
                                _quickAddArea(_quickAreaController.text);
                              } else {
                                _showAddAreaDialog();
                              }
                            },
                            child: const Text('சேர்'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Submit Button
                FilledButton(
                  onPressed: auth.isLoading ? null : _signUp,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: auth.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          l10n.createAccount,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
                const SizedBox(height: 16),

                // Already have account
                TextButton(
                  onPressed: () => context.go('/login'),
                  child: Text(l10n.alreadyHaveAccount),
                ),
                TextButton.icon(
                  onPressed: () => showRestoreBackupSheet(context, ref),
                  icon: const Icon(Icons.restore_outlined, size: 18),
                  label: const Text('பழைய காப்புநகல் மீட்டமை (Restore Backup)'),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
