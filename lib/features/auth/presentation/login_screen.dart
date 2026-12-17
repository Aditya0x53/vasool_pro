import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/widgets/restore_backup_sheet.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/services/settings_service.dart';
import 'package:vasool_pro/features/auth/providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    if (settings.rememberLogin && settings.savedUsername != null) {
      _usernameController.text = settings.savedUsername!;
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(authProvider.notifier).login(
          _usernameController.text.trim(),
          _passwordController.text,
        );
    if (!mounted) return;
    if (ok) {
      final remember = ref.read(settingsProvider).rememberLogin;
      if (remember) {
        await ref.read(settingsProvider.notifier).update(
              ref.read(settingsProvider).copyWith(
                    savedUsername: _usernameController.text.trim(),
                  ),
            );
      }
      if (!mounted) return;
      context.go('/home');
    } else {
      final l10n = context.l10n;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.invalidCredentials)),
      );
    }
  }

  Future<void> _biometricLogin() async {
    final ok = await ref.read(authProvider.notifier).loginWithBiometric();
    if (ok && mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final auth = ref.watch(authProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),
                const Icon(Icons.account_balance_wallet_rounded,
                    size: 72, color: AppColors.primary,),
                const SizedBox(height: 16),
                Text(
                  l10n.appTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                Text(
                  l10n.welcomeBack,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).hintColor,
                      ),
                ),
                const SizedBox(height: 40),
                TextFormField(
                  controller: _usernameController,
                  decoration: InputDecoration(
                    labelText: l10n.username,
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? l10n.username : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: l10n.password,
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? l10n.password : null,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Checkbox(
                      value: settings.rememberLogin,
                      onChanged: (v) {
                        ref.read(settingsProvider.notifier).update(
                              settings.copyWith(rememberLogin: v ?? false),
                            );
                      },
                    ),
                    Expanded(child: Text(l10n.rememberLogin)),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: auth.isLoading ? null : _login,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: auth.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.login),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _biometricLogin,
                        icon: const Icon(Icons.fingerprint),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(l10n.fingerprintLogin),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context.push('/pin'),
                        icon: const Icon(Icons.pin),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(l10n.pinLogin),
                        ),
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text(l10n.forgotPassword),
                        content: const Text(
                          'admin / admin123\ncollector1 / collector123',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(l10n.cancel),
                          ),
                        ],
                      ),
                    );
                  },
                  child: Text(l10n.forgotPassword),
                ),
                TextButton.icon(
                  onPressed: () => showRestoreBackupSheet(context, ref),
                  icon: const Icon(Icons.restore_outlined, size: 18),
                  label: const Text('பழைய காப்புநகல் மீட்டமை (Restore Backup)'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
