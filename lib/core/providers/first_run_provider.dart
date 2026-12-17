import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/core/services/settings_service.dart';

/// Checks if the app has been initialized (first run detection)
class FirstRunChecker {
  FirstRunChecker(this._ref);

  final Ref _ref;

  /// Returns true if this is the first run (no custom admin or onboarding not completed)
  Future<bool> isFirstRun() async {
    final settings = _ref.read(settingsProvider);
    if (!settings.hasSeenOnboarding) return true;
    final userRepo = _ref.read(authRepositoryProvider);
    final users = await userRepo.getAllUsers();
    return users.isEmpty || (users.length == 1 && users.first.id == 'admin-001');
  }

  /// Marks the app as initialized (call after first admin creation)
  Future<void> markAsInitialized() async {
    await _ref.read(settingsProvider.notifier).setHasSeenOnboarding(true);
  }
}

final firstRunCheckerProvider = Provider<FirstRunChecker>((ref) {
  return FirstRunChecker(ref);
});