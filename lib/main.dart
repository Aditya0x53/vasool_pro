import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/services/firebase_service.dart';
import 'package:vasool_pro/core/services/notification_service.dart';
import 'package:vasool_pro/core/services/settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  final settingsBox = await Hive.openBox<dynamic>(AppConstants.hiveBoxName);
  final prefs = await SharedPreferences.getInstance();

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      settingsBoxProvider.overrideWithValue(settingsBox),
    ],
  );

  try {
    await container.read(firebaseServiceProvider).initialize();
    await container.read(notificationServiceProvider).initialize();
  } catch (_) {
    // Firebase optional until configured
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const VasoolProApp(),
    ),
  );
}
