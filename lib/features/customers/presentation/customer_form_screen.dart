import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/data/models/area_model.dart';
import 'package:vasool_pro/data/models/user_model.dart';
import 'package:vasool_pro/features/customers/presentation/customers_screen.dart';

class CustomerFormScreen extends ConsumerStatefulWidget {
  const CustomerFormScreen({super.key, this.customerId});

  final String? customerId;

  @override
  ConsumerState<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends ConsumerState<CustomerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _fatherController = TextEditingController();
  final _phoneController = TextEditingController();
  final _altPhoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _aadharController = TextEditingController();
  final _notesController = TextEditingController();
  final _stopOrderController = TextEditingController(text: '1');
  int _collectionDay = 1;
  String? _photoPath;
  String? _areaId;
  String? _collectorId;
  List<AreaModel> _areas = [];
  List<UserModel> _collectors = [];
  bool _loading = true;

  static const _days = [
    MapEntry(1, 'திங்கள் / Monday'),
    MapEntry(2, 'செவ்வாய் / Tuesday'),
    MapEntry(3, 'புதன் / Wednesday'),
    MapEntry(4, 'வியாழன் / Thursday'),
    MapEntry(5, 'வெள்ளி / Friday'),
    MapEntry(6, 'சனி / Saturday'),
    MapEntry(7, 'ஞாயிறு / Sunday'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _fatherController.dispose();
    _phoneController.dispose();
    _altPhoneController.dispose();
    _addressController.dispose();
    _aadharController.dispose();
    _notesController.dispose();
    _stopOrderController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    _areas = await ref.read(areaRepositoryProvider).getAll();
    _collectors = await ref.read(authRepositoryProvider).getAllUsers(
          role: UserRole.collector,
        );

    if (widget.customerId != null) {
      final c = await ref
          .read(customerRepositoryProvider)
          .getById(widget.customerId!);
      if (c != null) {
        _nameController.text = c.name;
        _fatherController.text = c.fatherName ?? '';
        _phoneController.text = c.phone;
        _altPhoneController.text = c.altPhone ?? '';
        _addressController.text = c.address ?? '';
        _aadharController.text = c.aadhar ?? '';
        _notesController.text = c.notes ?? '';
        _stopOrderController.text = '${c.stopOrder}';
        _collectionDay = c.collectionDay;
        _photoPath = c.photoPath;
        _areaId = c.areaId;
        _collectorId = c.collectorId;
      }
    }

    setState(() => _loading = false);
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: source, maxWidth: 800);
    if (file != null) setState(() => _photoPath = file.path);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final repo = ref.read(customerRepositoryProvider);
    final stopOrder = int.tryParse(_stopOrderController.text.trim()) ?? 0;

    if (widget.customerId == null) {
      await repo.create(
        name: _nameController.text.trim(),
        fatherName: _fatherController.text.trim(),
        phone: _phoneController.text.trim(),
        altPhone: _altPhoneController.text.trim(),
        address: _addressController.text.trim(),
        aadhar: _aadharController.text.trim(),
        areaId: _areaId,
        collectorId: _collectorId,
        photoPath: _photoPath,
        notes: _notesController.text.trim(),
        collectionDay: _collectionDay,
        stopOrder: stopOrder,
      );
    } else {
      final existing = await repo.getById(widget.customerId!);
      if (existing != null) {
        await repo.update(
          existing.copyWith(
            name: _nameController.text.trim(),
            fatherName: _fatherController.text.trim(),
            phone: _phoneController.text.trim(),
            altPhone: _altPhoneController.text.trim(),
            address: _addressController.text.trim(),
            aadhar: _aadharController.text.trim(),
            areaId: _areaId,
            collectorId: _collectorId,
            photoPath: _photoPath,
            notes: _notesController.text.trim(),
            collectionDay: _collectionDay,
            stopOrder: stopOrder,
            updatedAt: DateTime.now(),
          ),
        );
      }
    }
    ref.invalidate(customersListProvider);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.newCustomer)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.customerId == null ? l10n.newCustomer : l10n.edit,
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: GestureDetector(
                onTap: () => showModalBottomSheet(
                  context: context,
                  builder: (_) => SafeArea(
                    child: Wrap(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.camera_alt),
                          title: Text(l10n.camera),
                          onTap: () {
                            Navigator.pop(context);
                            _pickImage(ImageSource.camera);
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.photo_library),
                          title: Text(l10n.gallery),
                          onTap: () {
                            Navigator.pop(context);
                            _pickImage(ImageSource.gallery);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                child: CircleAvatar(
                  radius: 48,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                  backgroundImage:
                      _photoPath != null ? FileImage(File(_photoPath!)) : null,
                  child: _photoPath == null
                      ? const Icon(Icons.camera_alt, size: 40)
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(labelText: l10n.customerName),
              validator: (v) =>
                  v == null || v.isEmpty ? l10n.customerName : null,
            ),
            TextFormField(
              controller: _fatherController,
              decoration: InputDecoration(labelText: l10n.fatherName),
            ),
            TextFormField(
              controller: _phoneController,
              decoration: InputDecoration(labelText: l10n.phone),
              keyboardType: TextInputType.phone,
              validator: (v) => v == null || v.isEmpty ? l10n.phone : null,
            ),
            TextFormField(
              controller: _altPhoneController,
              decoration: InputDecoration(labelText: l10n.altPhone),
              keyboardType: TextInputType.phone,
            ),
            TextFormField(
              controller: _addressController,
              decoration: InputDecoration(labelText: l10n.address),
              maxLines: 2,
            ),
            TextFormField(
              controller: _aadharController,
              decoration: InputDecoration(labelText: l10n.aadhar),
              keyboardType: TextInputType.number,
            ),
            DropdownButtonFormField<String>(
              initialValue: _areaId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.area),
              items: _areas
                  .map((a) => DropdownMenuItem(
                        value: a.id,
                        child: Text(a.name, overflow: TextOverflow.ellipsis),
                      ),)
                  .toList(),
              onChanged: (v) {
                setState(() {
                  _areaId = v;
                  if (v != null) {
                    final matched = _areas.where((a) => a.id == v).firstOrNull;
                    if (matched != null) {
                      _collectionDay = matched.collectionDay;
                    }
                  }
                });
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _collectionDay,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'வசூல் நாள் (Collection Day)',
                prefixIcon: Icon(Icons.calendar_today),
              ),
              items: _days
                  .map(
                    (d) => DropdownMenuItem(
                      value: d.key,
                      child: Text(d.value, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _collectionDay = v ?? 1),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _stopOrderController,
              decoration: const InputDecoration(
                labelText: 'பாதை வரிசை எண் (Route Stop #)',
                prefixIcon: Icon(Icons.format_list_numbered),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _collectorId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.collector),
              items: _collectors
                  .map((c) => DropdownMenuItem(
                        value: c.id,
                        child: Text(c.name, overflow: TextOverflow.ellipsis),
                      ),)
                  .toList(),
              onChanged: (v) => setState(() => _collectorId = v),
            ),
            TextFormField(
              controller: _notesController,
              decoration: InputDecoration(labelText: l10n.notes),
              maxLines: 2,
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
      ),
    );
  }
}
