import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/data/models/user_model.dart';

class AuthState {
  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.requiresPin = false,
  });

  final UserModel? user;
  final bool isLoading;
  final String? error;
  final bool requiresPin;

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    String? error,
    bool? requiresPin,
    bool clearUser = false,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      requiresPin: requiresPin ?? this.requiresPin,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._ref) : super(const AuthState()) {
    _restoreSession();
  }

  final Ref _ref;
  final _localAuth = LocalAuthentication();

  Future<void> _restoreSession() async {
    state = state.copyWith(isLoading: true);
    final repo = _ref.read(authRepositoryProvider);
    final user = await repo.getCurrentUser();
    if (user != null) {
      state = state.copyWith(user: user, isLoading: false);
    } else {
      state = state.copyWith(isLoading: false, clearUser: true);
    }
  }

  Future<bool> login(String username, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = _ref.read(authRepositoryProvider);
      final user = await repo.login(username, password);
      if (user == null) {
        state = state.copyWith(
          isLoading: false,
          error: 'invalid_credentials',
        );
        return false;
      }
      await _ref.read(auditRepositoryProvider).logLogin(userId: user.id, username: username);
      state = state.copyWith(user: user, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> createUser({
    required String username,
    required String password,
    required String name,
    String? phone,
    required UserRole role,
    String? areaId,
    List<String> servedAreas = const [],
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = _ref.read(authRepositoryProvider);
      await repo.createUser(
        username: username,
        password: password,
        name: name,
        phone: phone,
        role: role,
        areaId: areaId,
        servedAreas: servedAreas,
      );
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> loginWithBiometric() async {
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      if (!canCheck) return false;
      final authenticated = await _localAuth.authenticate(
        localizedReason: 'வசூல PRO - கைரேகை உள்நுழைவு',
        options: const AuthenticationOptions(biometricOnly: true),
      );
      if (!authenticated) return false;
      final repo = _ref.read(authRepositoryProvider);
      final user = await repo.getCurrentUser();
      if (user == null) return false;
      state = state.copyWith(user: user);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> verifyPin(String pin) async {
    final repo = _ref.read(authRepositoryProvider);
    final valid = await repo.verifyPin(pin);
    if (valid) {
      final user = await repo.getCurrentUser();
      state = state.copyWith(user: user, requiresPin: false);
    }
    return valid;
  }

  Future<void> logout() async {
    final userId = state.user?.id;
    if (userId != null) {
      await _ref.read(auditRepositoryProvider).logLogout(userId: userId);
    }
    await _ref.read(authRepositoryProvider).logout();
    state = const AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});

final currentUserProvider = Provider<UserModel?>((ref) {
  return ref.watch(authProvider).user;
});