import '../entities/ai_provider.dart';
import '../repositories/settings_repository.dart';

/// Retrieves the currently active AI provider configuration.
///
/// Returns `null` if no provider has been configured yet.
class GetSettings {
  final SettingsRepository _repository;

  /// Creates a [GetSettings] use case with the given [repository].
  const GetSettings(SettingsRepository repository) : _repository = repository;

  /// Executes the use case, returning the active [AIProvider] or `null`.
  Future<AIProvider?> call() {
    return _repository.getActiveProvider();
  }
}
