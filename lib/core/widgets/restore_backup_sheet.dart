import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:vasool_pro/core/services/backup_service.dart';
import 'package:vasool_pro/features/auth/providers/auth_provider.dart';

/// Opens a bottom sheet to restore a VASOOL PRO SQLite (.db) backup either from
/// any file on the device (Downloads, WhatsApp, Google Drive) or from local
/// app backups.
Future<void> showRestoreBackupSheet(
  BuildContext context,
  WidgetRef ref,
) async {
  final backupService = ref.read(backupServiceProvider);
  final localBackups = await backupService.listBackups();
  if (!context.mounted) return;

  final selectedPath = await showModalBottomSheet<String>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'காப்புநகல் மீட்டமை (Restore Backup)',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              const Text(
                'பழைய மொபைலிலிருந்து பகிரப்பட்ட .db கோப்பைத் தேர்ந்தெடுக்கவும்.',
                style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () async {
                  final picked = await backupService.pickBackupFile();
                  if (sheetCtx.mounted && picked != null) {
                    Navigator.pop(sheetCtx, picked);
                  }
                },
                icon: const Icon(Icons.folder_open_outlined),
                label: const Text('கோப்பிலிருந்து தேர்ந்தெடு (Pick .db File)'),
              ),
              if (localBackups.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'சாதனத்தில் உள்ள காப்புநகல்கள் (Local Backups)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: localBackups.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, idx) {
                      final file = localBackups[idx];
                      final name = p.basename(file.path);
                      return ListTile(
                        dense: true,
                        leading: const Icon(Icons.storage_outlined, size: 20),
                        title: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () => Navigator.pop(sheetCtx, file.path),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );

  if (selectedPath == null || !context.mounted) return;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogCtx) => AlertDialog(
      title: const Text('காப்புநகலை மீட்டமைக்கவா?'),
      content: Text(
        'தேர்ந்தெடுக்கப்பட்ட கோப்பு: ${p.basename(selectedPath)}\n\n'
        'இது தற்போதைய சாதனத் தரவை மாற்றும். தொடரலாமா? '
        '(This will replace current data on this phone.)',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogCtx, false),
          child: const Text('ரத்து (Cancel)'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogCtx, true),
          child: const Text('மீட்டமை (Restore)'),
        ),
      ],
    ),
  );

  if (confirmed != true || !context.mounted) return;

  final result = await backupService.importDatabase(selectedPath);
  if (!context.mounted) return;

  if (!result.success) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.errorMessage ?? 'மீட்டமைப்பு தோல்வியடைந்தது'),
        backgroundColor: const Color(0xFFDC2626),
      ),
    );
    return;
  }

  await ref.read(authProvider.notifier).logout();
  if (!context.mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text(
        'காப்புநகல் மீட்டமைக்கப்பட்டது — மீண்டும் உள்நுழையவும் (Backup restored — please log in)',
      ),
      backgroundColor: Color(0xFF059669),
    ),
  );
  context.go('/login');
}
