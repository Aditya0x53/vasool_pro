import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/core/utils/formatters.dart';
import 'package:vasool_pro/data/models/collection_model.dart';
import 'package:vasool_pro/features/collection/presentation/collection_screen.dart';
import 'package:vasool_pro/features/dashboard/presentation/dashboard_screen.dart';

class RevokeCollectionDialog extends ConsumerStatefulWidget {
  const RevokeCollectionDialog({
    super.key,
    required this.collection,
    required this.customerName,
    this.onRevoked,
  });

  final CollectionModel collection;
  final String customerName;
  final VoidCallback? onRevoked;

  static Future<bool?> show(
    BuildContext context, {
    required CollectionModel collection,
    required String customerName,
    VoidCallback? onRevoked,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => RevokeCollectionDialog(
        collection: collection,
        customerName: customerName,
        onRevoked: onRevoked,
      ),
    );
  }

  @override
  ConsumerState<RevokeCollectionDialog> createState() =>
      _RevokeCollectionDialogState();
}

class _RevokeCollectionDialogState
    extends ConsumerState<RevokeCollectionDialog> {
  final _passwordController = TextEditingController();
  final _customReasonController = TextEditingController();
  String _selectedReason = 'தவறான வாடிக்கையாளர் / Wrong Customer';
  bool _loading = false;
  String? _errorMessage;
  bool _obscurePassword = true;

  static const _reasons = [
    'தவறான வாடிக்கையாளர் / Wrong Customer',
    'தவறான தொகை / Incorrect Amount',
    'இருமுறை பதிவு செய்யப்பட்டது / Duplicate Entry',
    'வாடிக்கையாளர் ரத்து செய்தார் / Cancelled by Customer',
    'இதர காரணம் / Other Reason',
  ];

  @override
  void dispose() {
    _passwordController.dispose();
    _customReasonController.dispose();
    super.dispose();
  }

  Future<void> _handleRevoke() async {
    final password = _passwordController.text.trim();
    if (password.isEmpty) {
      setState(() => _errorMessage = 'கடவுச்சொல்லை உள்ளிடவும் / Enter password');
      return;
    }

    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final authRepo = ref.read(authRepositoryProvider);
      final isPasswordCorrect =
          await authRepo.verifyCurrentUserPassword(password);

      if (!isPasswordCorrect) {
        setState(() {
          _loading = false;
          _errorMessage =
              'தவறான கடவுச்சொல்! / Incorrect Password. Authorization failed.';
        });
        return;
      }

      final currentUser = await authRepo.getCurrentUser();
      final reason = _selectedReason.startsWith('இதர')
          ? _customReasonController.text.trim()
          : _selectedReason;

      await ref.read(collectionRepositoryProvider).revokeCollection(
            collectionId: widget.collection.id,
            reason: reason.isEmpty ? 'Revoked by user' : reason,
            userId: currentUser?.id ?? 'admin',
          );

      ref.invalidate(collectionsProvider);
      ref.invalidate(dashboardStatsProvider);

      if (mounted) {
        widget.onRevoked?.call();
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.error,
            content: Text(
              'ரசீது வெற்றிகரமாக ரத்து செய்யப்பட்டது / Transaction successfully revoked!',
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _loading = false;
        _errorMessage = '$e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: AppColors.error),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'வசூலை ரத்து செய் (Revoke)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.error.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'வாடிக்கையாளர்: ${widget.customerName}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text('ரசீது எண்: ${widget.collection.receiptNumber}'),
                  Text(
                    'தொகை: ${CurrencyFormatter.format(widget.collection.amount)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.error,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'ரத்து செய்வதற்கான காரணம் (Reason):',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: _selectedReason,
              isExpanded: true,
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                border: OutlineInputBorder(),
              ),
              items: _reasons
                  .map(
                    (r) => DropdownMenuItem(
                      value: r,
                      child: Text(r, style: const TextStyle(fontSize: 13)),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedReason = v);
              },
            ),
            if (_selectedReason.startsWith('இதர')) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _customReasonController,
                decoration: const InputDecoration(
                  labelText: 'காரணத்தை உள்ளிடவும் / Enter reason',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Text(
              'உறுதிப்படுத்த உங்கள் கடவுச்சொல்லை உள்ளிடவும்:',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: 'கடவுச்சொல் (Password)',
                prefixIcon: const Icon(Icons.lock_outline),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorMessage!,
                style: const TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.pop(context, false),
          child: const Text('ரத்து செய் (Cancel)'),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: AppColors.error),
          onPressed: _loading ? null : _handleRevoke,
          icon: _loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Icon(Icons.delete_forever),
          label: const Text('உறுதி செய் (Revoke)'),
        ),
      ],
    );
  }
}
