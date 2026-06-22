import 'package:sqflite/sqflite.dart';

import 'package:ai_chat_assistant/core/errors/app_exceptions.dart';
import 'package:ai_chat_assistant/data/datasources/local/database_helper.dart';
import 'package:ai_chat_assistant/data/models/ai_provider_model.dart';

/// Local datasource responsible for persisting and retrieving application
/// settings from the SQLite database.
///
/// Settings are stored as key-value pairs in the `app_settings` table.
/// AI provider configurations are stored in the `ai_providers` table with
/// the active provider's id referenced in `app_settings`.
class SettingsLocalDataSource {
  /// The database helper used to obtain a [Database] reference.
  final DatabaseHelper _databaseHelper;

  /// Creates a [SettingsLocalDataSource] with the given [databaseHelper].
  SettingsLocalDataSource({required DatabaseHelper databaseHelper})
      : _databaseHelper = databaseHelper;

  /// Returns the currently active [AIProviderModel], or `null` if none
  /// has been configured.
  ///
  /// Looks up the `active_provider_id` key in `app_settings`, then fetches
  /// the corresponding row from `ai_providers`.
  ///
  /// Throws [LocalStorageException] if the query fails.
  Future<AIProviderModel?> getActiveProvider() async {
    try {
      final db = await _databaseHelper.database;

      // Look up the active provider id from settings.
      final settingsRows = await db.query(
        'app_settings',
        where: 'key = ?',
        whereArgs: ['active_provider_id'],
      );
      if (settingsRows.isEmpty) return null;

      final providerId = settingsRows.first['value'] as String;

      // Fetch the provider record.
      final providerRows = await db.query(
        'ai_providers',
        where: 'id = ?',
        whereArgs: [providerId],
      );
      if (providerRows.isEmpty) return null;

      return AIProviderModel.fromJson(providerRows.first);
    } catch (e) {
      throw LocalStorageException(
        'Failed to load active provider: ${e.toString()}',
      );
    }
  }

  /// Saves an [AIProviderModel] as the active provider.
  ///
  /// Upserts the provider into `ai_providers` and sets its id as the
  /// `active_provider_id` in `app_settings`.
  ///
  /// Throws [LocalStorageException] if the operation fails.
  Future<void> saveProvider(AIProviderModel model) async {
    try {
      final db = await _databaseHelper.database;

      // Upsert the provider record.
      await db.insert(
        'ai_providers',
        model.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Set this provider as the active one.
      await db.insert(
        'app_settings',
        {'key': 'active_provider_id', 'value': model.id},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw LocalStorageException(
        'Failed to save provider: ${e.toString()}',
      );
    }
  }

  /// Returns the current dark mode preference.
  ///
  /// Defaults to `false` if no preference has been saved.
  ///
  /// Throws [LocalStorageException] if the query fails.
  Future<bool> getDarkMode() async {
    try {
      final db = await _databaseHelper.database;
      final results = await db.query(
        'app_settings',
        where: 'key = ?',
        whereArgs: ['dark_mode'],
      );
      if (results.isEmpty) return false;
      return results.first['value'] == 'true';
    } catch (e) {
      throw LocalStorageException(
        'Failed to load dark mode setting: ${e.toString()}',
      );
    }
  }

  /// Persists the dark mode preference.
  ///
  /// Throws [LocalStorageException] if the operation fails.
  Future<void> saveDarkMode(bool isDarkMode) async {
    try {
      final db = await _databaseHelper.database;
      await db.insert(
        'app_settings',
        {'key': 'dark_mode', 'value': isDarkMode.toString()},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw LocalStorageException(
        'Failed to save dark mode setting: ${e.toString()}',
      );
    }
  }
}
