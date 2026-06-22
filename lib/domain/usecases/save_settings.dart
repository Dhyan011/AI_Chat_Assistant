import '../entities/ai_provider.dart';
import '../repositories/settings_repository.dart';

/// Persists an AI provider configuration as the active provider.
class SaveSettings {
  final SettingsRepository _repository;

  /// Creates a [SaveSettings] use case with the given [repository].
  const SaveSettings(SettingsRepository repository) : _repository = repository;

  /// Executes the use case, saving the given [provider] as active.
  Future<void> call(AIProvider provider) {
    return _repository.saveProvider(provider);
  }
}
