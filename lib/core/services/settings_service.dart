import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';

class AppSettings {
  const AppSettings({
    this.locale = AppConstants.defaultLocale,
    this.themeMode = ThemeMode.light,
    this.pinEnabled = false,
    this.biometricEnabled = false,
    this.rememberLogin = false,
    this.savedUsername,
    this.pinHash,
  });

  final String locale;
  final ThemeMode themeMode;
  final bool pinEnabled;
  final bool biometricEnabled;
  final bool rememberLogin;
  final String? savedUsername;
  final String? pinHash;

  AppSettings copyWith({
    String? locale,
    ThemeMode? themeMode,
    bool? pinEnabled,
    bool? biometricEnabled,
    bool? rememberLogin,
    String? savedUsername,
    String? pinHash,
  }) {
    return AppSettings(
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
      pinEnabled: pinEnabled ?? this.pinEnabled,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      rememberLogin: rememberLogin ?? this.rememberLogin,
      savedUsername: savedUsername ?? this.savedUsername,
      pinHash: pinHash ?? this.pinHash,
    );
  }
}

class SettingsService {
  SettingsService(this._prefs, this._box);

  final SharedPreferences _prefs;
  final Box<dynamic> _box;

  static const _localeKey = 'locale';
  static const _themeKey = 'theme_mode';
  static const _pinEnabledKey = 'pin_enabled';
  static const _biometricKey = 'biometric_enabled';
  static const _rememberKey = 'remember_login';
  static const _usernameKey = 'saved_username';
  static const _pinHashKey = 'pin_hash';

  AppSettings load() {
    final themeIndex = _prefs.getInt(_themeKey) ?? 0;
    return AppSettings(
      locale: _prefs.getString(_localeKey) ?? AppConstants.defaultLocale,
      themeMode: ThemeMode.values[themeIndex.clamp(0, 2)],
      pinEnabled: _prefs.getBool(_pinEnabledKey) ?? false,
      biometricEnabled: _prefs.getBool(_biometricKey) ?? false,
      rememberLogin: _prefs.getBool(_rememberKey) ?? false,
      savedUsername: _prefs.getString(_usernameKey),
      pinHash: _box.get(_pinHashKey) as String?,
    );
  }

  Future<void> save(AppSettings settings) async {
    await _prefs.setString(_localeKey, settings.locale);
    await _prefs.setInt(_themeKey, settings.themeMode.index);
    await _prefs.setBool(_pinEnabledKey, settings.pinEnabled);
    await _prefs.setBool(_biometricKey, settings.biometricEnabled);
    await _prefs.setBool(_rememberKey, settings.rememberLogin);
    if (settings.savedUsername != null) {
      await _prefs.setString(_usernameKey, settings.savedUsername!);
    }
    if (settings.pinHash != null) {
      await _box.put(_pinHashKey, settings.pinHash);
    }
  }

  Future<void> setLocale(String locale) async {
    await _prefs.setString(_localeKey, locale);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setInt(_themeKey, mode.index);
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Initialize in main()');
});

final settingsBoxProvider = Provider<Box<dynamic>>((ref) {
  throw UnimplementedError('Initialize in main()');
});

final settingsServiceProvider = Provider<SettingsService>((ref) {
  return SettingsService(
    ref.watch(sharedPreferencesProvider),
    ref.watch(settingsBoxProvider),
  );
});

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier(this._service) : super(_service.load());

  final SettingsService _service;

  Future<void> update(AppSettings settings) async {
    state = settings;
    await _service.save(settings);
  }

  Future<void> setLocale(String locale) async {
    state = state.copyWith(locale: locale);
    await _service.setLocale(locale);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _service.setThemeMode(mode);
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier(ref.watch(settingsServiceProvider));
});

final localeProvider = Provider<Locale>((ref) {
  final code = ref.watch(settingsProvider).locale;
  return Locale(code);
});

final themeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(settingsProvider).themeMode;
});
