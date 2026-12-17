import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/core/services/backup_service.dart';
import 'package:vasool_pro/core/services/settings_service.dart';
import 'package:vasool_pro/core/widgets/restore_backup_sheet.dart';
import 'package:vasool_pro/features/auth/providers/auth_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final user = ref.watch(currentUserProvider);
    final isAdmin = user?.isAdmin ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF0B192C),
        foregroundColor: Colors.white,
        title: Text(
          l10n.settings,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        children: [
          // User Profile Card
          Container(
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
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                  ),
                  child: Center(
                    child: Text(
                      user?.name.characters.firstOrNull ?? 'V',
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? 'வசூல் புரோ பயனர்',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '@${user?.username ?? 'admin'}',
                        style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.7)),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: isAdmin ? const Color(0xFF059669) : const Color(0xFF1E40AF),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isAdmin ? 'நிர்வாகி (Admin)' : 'வசூலிப்பாளர் (Collector)',
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Section 1: Language & Theme
          _buildSectionHeader('மொழி மற்றும் தோற்றம் (Display)'),
          Container(
            decoration: _cardBoxDecoration(),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language, color: Color(0xFF1E40AF)),
                  title: Text(l10n.language),
                  subtitle: Text(settings.locale == 'ta' ? 'தமிழ் (Tamil)' : 'English'),
                  trailing: const Icon(Icons.chevron_right, color: Color(0xFF94A3B8)),
                  onTap: () => _showLanguageDialog(context, ref),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.palette_outlined, color: Color(0xFF1E40AF)),
                  title: Text(l10n.theme),
                  subtitle: Text(settings.themeMode == ThemeMode.dark ? l10n.darkTheme : l10n.lightTheme),
                  trailing: Switch(
                    activeThumbColor: const Color(0xFF1E40AF),
                    value: settings.themeMode == ThemeMode.dark,
                    onChanged: (v) {
                      ref.read(settingsProvider.notifier).setThemeMode(
                            v ? ThemeMode.dark : ThemeMode.light,
                          );
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Section 2: Security
          _buildSectionHeader('பாதுகாப்பு (Security)'),
          Container(
            decoration: _cardBoxDecoration(),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.pin_outlined, color: Color(0xFF1E40AF)),
                  title: Text(l10n.pinLock),
                  subtitle: Text(settings.pinEnabled ? 'செயலில் உள்ளது (Active)' : 'முடக்கப்பட்டது'),
                  trailing: Switch(
                    activeThumbColor: const Color(0xFF1E40AF),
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
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.fingerprint, color: Color(0xFF1E40AF)),
                  title: Text(l10n.fingerprintLock),
                  subtitle: Text(settings.biometricEnabled ? 'செயலில் உள்ளது (Active)' : 'முடக்கப்பட்டது'),
                  trailing: Switch(
                    activeThumbColor: const Color(0xFF1E40AF),
                    value: settings.biometricEnabled,
                    onChanged: (v) {
                      ref.read(settingsProvider.notifier).update(
                            settings.copyWith(biometricEnabled: v),
                          );
                    },
                  ),
                ),
              ],
            ),
          ),

          if (isAdmin) ...[
            const SizedBox(height: 16),
            // Section 3: Business Management (Admin only)
            _buildSectionHeader('வணிக மேலாண்மை (Management)'),
            Container(
              decoration: _cardBoxDecoration(),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.map_outlined, color: Color(0xFF1E40AF)),
                    title: Text(l10n.areaManagement),
                    subtitle: const Text('ஏரியாக்கள் மற்றும் வழித்தடங்கள்'),
                    trailing: const Icon(Icons.chevron_right, color: Color(0xFF94A3B8)),
                    onTap: () => context.push('/areas'),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.person_add_alt_1_outlined, color: Color(0xFF1E40AF)),
                    title: Text(l10n.createUser),
                    subtitle: const Text('புதிய வசூலிப்பாளர் கணக்கு துவங்குதல்'),
                    trailing: const Icon(Icons.chevron_right, color: Color(0xFF94A3B8)),
                    onTap: () => _createUserDialog(context, ref),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Section 4: Backup & Sync
          _buildSectionHeader('காப்புநகல் & தரவு (Backup & Sync)'),
          Container(
            decoration: _cardBoxDecoration(),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.backup_outlined, color: Color(0xFF1E40AF)),
                  title: Text('${l10n.backup} & Share'),
                  subtitle: const Text('காப்புநகல் எடுத்து WhatsApp / Drive மூலம் பகிரவும்'),
                  trailing: const Icon(Icons.share_outlined, size: 20, color: Color(0xFF64748B)),
                  onTap: () async {
                    final result =
                        await ref.read(backupServiceProvider).exportAndShareDatabase();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          result.success
                              ? 'காப்புநகல் உருவாக்கப்பட்டது: ${result.filePath}'
                              : (result.errorMessage ?? 'காப்புநகல் தோல்வியடைந்தது'),
                        ),
                        backgroundColor: result.success
                            ? const Color(0xFF059669)
                            : const Color(0xFFDC2626),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.restore_outlined, color: Color(0xFF1E40AF)),
                  title: Text(l10n.restore),
                  subtitle: const Text('பழைய மொபைல் .db கோப்பைத் தேர்ந்தெடுத்து மீட்டமைக்கவும்'),
                  trailing: const Icon(Icons.folder_open_outlined, size: 20, color: Color(0xFF64748B)),
                  onTap: () => showRestoreBackupSheet(context, ref),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.cloud_sync_outlined, color: Color(0xFF1E40AF)),
                  title: const Text('சர்வர் ஒத்திசைவு (Sync)'),
                  subtitle: const Text('ஆஃப்லைன் பதிவுகளை கிளவுடில் ஏற்றுதல்'),
                  trailing: const Icon(Icons.sync, size: 20, color: Color(0xFF64748B)),
                  onTap: () async {
                    final count = await ref.read(syncServiceProvider).syncPending();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${l10n.syncComplete}: $count பதிவுகள்'),
                          backgroundColor: const Color(0xFF059669),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Section 5: App Info
          _buildSectionHeader('செயலி விபரம் (About)'),
          Container(
            decoration: _cardBoxDecoration(),
            child: const Column(
              children: [
                ListTile(
                  leading: Icon(Icons.verified_outlined, color: Color(0xFF1E40AF)),
                  title: Text('VASOOL PRO Microfinance'),
                  subtitle: Text('பதிப்பு (Version) 1.0.0 • Tamil Nadu Edition'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Logout Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFDC2626),
                side: const BorderSide(color: Color(0xFFFCA5A5)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                backgroundColor: const Color(0xFFFEF2F2),
              ),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(l10n.logout),
                    content: const Text('கணக்கிலிருந்து நிச்சயமாக வெளியேற வேண்டுமா?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
                      FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(l10n.logout),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await ref.read(authProvider.notifier).logout();
                  if (context.mounted) context.go('/login');
                }
              },
              icon: const Icon(Icons.logout, size: 18),
              label: Text(
                l10n.logout,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Color(0xFF64748B),
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  BoxDecoration _cardBoxDecoration() {
    return BoxDecoration(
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
              title: const Text('தமிழ் (Tamil)'),
              trailing: ref.read(settingsProvider).locale == 'ta'
                  ? const Icon(Icons.check, color: Color(0xFF1E40AF))
                  : null,
              onTap: () {
                ref.read(settingsProvider.notifier).setLocale('ta');
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: const Text('English'),
              trailing: ref.read(settingsProvider).locale == 'en'
                  ? const Icon(Icons.check, color: Color(0xFF1E40AF))
                  : null,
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
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF1E40AF)),
            onPressed: () async {
              if (controller.text.length >= 4) {
                await ref.read(authRepositoryProvider).setPin(controller.text);
                await ref.read(settingsProvider.notifier).update(
                      ref.read(settingsProvider).copyWith(pinEnabled: true),
                    );
                if (ctx.mounted) Navigator.pop(ctx);
              }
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
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: username,
                  decoration: InputDecoration(labelText: l10n.username),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: password,
                  decoration: InputDecoration(labelText: l10n.password),
                  obscureText: true,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: name,
                  decoration: InputDecoration(labelText: l10n.customerName),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<UserRole>(
                  initialValue: role,
                  decoration: const InputDecoration(labelText: 'பங்கு (Role)'),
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
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF1E40AF)),
              onPressed: () async {
                if (username.text.isNotEmpty && password.text.isNotEmpty) {
                  await ref.read(authRepositoryProvider).createUser(
                        username: username.text,
                        password: password.text,
                        name: name.text,
                        role: role,
                      );
                  if (ctx.mounted) Navigator.pop(ctx);
                }
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
