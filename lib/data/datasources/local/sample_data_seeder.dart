import 'package:sqflite/sqflite.dart';

class SampleDataSeeder {
  SampleDataSeeder._();

  static Future<void> seedIfEmpty(Database db) async {
    // Do NOT insert any hardcoded data - everything should be entered manually by admin
    // This ensures areas, users, and other data are created by the admin during first run

    // Just check if the database is initialized by seeing if the settings table exists
    // If it doesn't exist, we don't need to do anything as tables will be created on first access

    // We return early to prevent any sample data from being inserted
    return;
  }
}