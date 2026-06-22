import '../repositories/settings_repository.dart';

/// Retrieves the current dark mode preference.
class GetDarkMode {
  final SettingsRepository _repository;

  /// Creates a [GetDarkMode] use case with the given [repository].
  const GetDarkMode(SettingsRepository repository) : _repository = repository;

  /// Executes the use case, returning `true` if dark mode is enabled.
  Future<bool> call() {
    return _repository.getDarkMode();
  }
}
