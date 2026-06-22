import '../repositories/settings_repository.dart';

/// Persists the dark mode preference.
class SaveDarkMode {
  final SettingsRepository _repository;

  /// Creates a [SaveDarkMode] use case with the given [repository].
  const SaveDarkMode(SettingsRepository repository) : _repository = repository;

  /// Executes the use case, saving the given [isDarkMode] preference.
  Future<void> call(bool isDarkMode) {
    return _repository.saveDarkMode(isDarkMode);
  }
}
