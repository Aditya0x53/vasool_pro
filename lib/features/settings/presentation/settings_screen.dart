import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/core/services/backup_service.dart';
import 'package:vasool_pro/core/services/settings_service.dart';
import 'package:vasool_pro/core/services/sync_service.dart';
import 'package:vasool_pro/features/auth/providers/auth_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(l10n.language),
            subtitle: Text(settings.locale == 'ta' ? l10n.tamil : l10n.english),
            onTap: () => _showLanguageDialog(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: Text(l10n.theme),
            subtitle: Text(
              settings.themeMode == ThemeMode.dark
                  ? l10n.darkTheme
                  : l10n.lightTheme,
            ),
            trailing: Switch(
              value: settings.themeMode == ThemeMode.dark,
              onChanged: (v) {
                ref.read(settingsProvider.notifier).setThemeMode(
                      v ? ThemeMode.dark : ThemeMode.light,
                    );
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.pin),
            title: Text(l10n.pinLock),
            trailing: Switch(
              value: settings.pinEnabled,
              onChanged: (v) async {
                if (v) {
                  await _setPinDialog(context, ref);
                } else {
                  await ref.read(authRepositoryProvider).clearPin();
                  await ref.read(settingsProvider.notifier).update(
                        settings.copyWith(pinEnabled: false),
                      );
                }
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.fingerprint),
            title: Text(l10n.fingerprintLock),
            trailing: Switch(
              value: settings.biometricEnabled,
              onChanged: (v) {
                ref.read(settingsProvider.notifier).update(
                      settings.copyWith(biometricEnabled: v),
                    );
              },
            ),
          ),
          if (user?.isAdmin ?? false) ...[
            ListTile(
              leading: const Icon(Icons.map),
              title: Text(l10n.areaManagement),
              onTap: () => context.push('/areas'),
            ),
            ListTile(
              leading: const Icon(Icons.person_add),
              title: Text(l10n.createUser),
              onTap: () => _createUserDialog(context, ref),
            ),
          ],
          ListTile(
            leading: const Icon(Icons.backup),
            title: Text(l10n.backup),
            onTap: () async {
              final result =
                  await ref.read(backupServiceProvider).exportDatabase();
              if (context.mounted && result.success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${l10n.backup}: ${result.filePath}')),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.restore),
            title: Text(l10n.restore),
            onTap: () async {
              final backups =
                  await ref.read(backupServiceProvider).listBackups();
              if (backups.isEmpty) return;
              await ref
                  .read(backupServiceProvider)
                  .importDatabase(backups.first.path);
            },
          ),
          ListTile(
            leading: const Icon(Icons.sync),
            title: Text(l10n.syncing),
            onTap: () async {
              final count =
                  await ref.read(syncServiceProvider).syncPending();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${l10n.syncComplete}: $count'),
                  ),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.aboutApp),
            subtitle: Text('${l10n.version} 1.0.0'),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: Text(l10n.logout, style: const TextStyle(color: AppColors.error)),
            onTap: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showLanguageDialog(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.language),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(l10n.tamil),
              onTap: () {
                ref.read(settingsProvider.notifier).setLocale('ta');
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: Text(l10n.english),
              onTap: () {
                ref.read(settingsProvider.notifier).setLocale('en');
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setPinDialog(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.setPin),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          obscureText: true,
          maxLength: 6,
          decoration: InputDecoration(labelText: l10n.enterPin),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              await ref.read(authRepositoryProvider).setPin(controller.text);
              await ref.read(settingsProvider.notifier).update(
                    ref.read(settingsProvider).copyWith(pinEnabled: true),
                  );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  Future<void> _createUserDialog(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final username = TextEditingController();
    final password = TextEditingController();
    final name = TextEditingController();
    var role = UserRole.collector;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (_, setState) => AlertDialog(
          title: Text(l10n.createUser),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: username,
                decoration: InputDecoration(labelText: l10n.username),
              ),
              TextField(
                controller: password,
                decoration: InputDecoration(labelText: l10n.password),
                obscureText: true,
              ),
              TextField(
                controller: name,
                decoration: InputDecoration(labelText: l10n.customerName),
              ),
              DropdownButtonFormField<UserRole>(
                value: role,
                items: UserRole.values
                    .map(
                      (r) => DropdownMenuItem(
                        value: r,
                        child: Text(r == UserRole.admin ? l10n.admin : l10n.collector),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => role = v!),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () async {
                await ref.read(authRepositoryProvider).createUser(
                      username: username.text,
                      password: password.text,
                      name: name.text,
                      role: role,
                    );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
