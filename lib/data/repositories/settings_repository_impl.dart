import 'package:ai_chat_assistant/core/errors/app_exceptions.dart';
import 'package:ai_chat_assistant/data/datasources/local/settings_local_datasource.dart';
import 'package:ai_chat_assistant/data/models/ai_provider_model.dart';
import 'package:ai_chat_assistant/domain/entities/ai_provider.dart';
import 'package:ai_chat_assistant/domain/repositories/settings_repository.dart';

/// Concrete implementation of [SettingsRepository] that delegates
/// persistence to [SettingsLocalDataSource].
///
/// Handles the translation between domain [AIProvider] entities and
/// data [AIProviderModel] objects, and ensures all errors are surfaced
/// as [AppException] subtypes.
class SettingsRepositoryImpl implements SettingsRepository {
  /// The local datasource used for settings persistence.
  final SettingsLocalDataSource _localDataSource;

  /// Creates a [SettingsRepositoryImpl] with the given [localDataSource].
  SettingsRepositoryImpl({
    required SettingsLocalDataSource localDataSource,
  }) : _localDataSource = localDataSource;

  /// Returns the currently active [AIProvider], or `null` if none
  /// has been configured.
  @override
  Future<AIProvider?> getActiveProvider() async {
    try {
      final model = await _localDataSource.getActiveProvider();
      return model?.toEntity();
    } on AppException {
      rethrow;
    } catch (e) {
      throw LocalStorageException(
        'Failed to get active provider: ${e.toString()}',
      );
    }
  }

  /// Saves an [AIProvider] as the active provider.
  @override
  Future<void> saveProvider(AIProvider provider) async {
    try {
      final model = AIProviderModel.fromEntity(provider);
      await _localDataSource.saveProvider(model);
    } on AppException {
      rethrow;
    } catch (e) {
      throw LocalStorageException(
        'Failed to save provider: ${e.toString()}',
      );
    }
  }

  /// Returns the current dark mode preference, defaulting to `false`.
  @override
  Future<bool> getDarkMode() async {
    try {
      return await _localDataSource.getDarkMode();
    } on AppException {
      rethrow;
    } catch (e) {
      throw LocalStorageException(
        'Failed to get dark mode setting: ${e.toString()}',
      );
    }
  }

  /// Persists the dark mode preference.
  @override
  Future<void> saveDarkMode(bool isDarkMode) async {
    try {
      await _localDataSource.saveDarkMode(isDarkMode);
    } on AppException {
      rethrow;
    } catch (e) {
      throw LocalStorageException(
        'Failed to save dark mode setting: ${e.toString()}',
      );
    }
  }
}
