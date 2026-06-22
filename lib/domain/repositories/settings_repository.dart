import '../entities/ai_provider.dart';

/// Contract for persisting and retrieving application settings.
///
/// Manages the active AI provider configuration and UI preferences
/// such as dark mode.
abstract class SettingsRepository {
  /// Returns the currently active [AIProvider], or `null` if none is configured.
  Future<AIProvider?> getActiveProvider();

  /// Persists the given [provider] as the active AI provider configuration.
  Future<void> saveProvider(AIProvider provider);

  /// Returns `true` if dark mode is enabled, `false` otherwise.
  Future<bool> getDarkMode();

  /// Persists the dark mode preference.
  Future<void> saveDarkMode(bool isDarkMode);
}
