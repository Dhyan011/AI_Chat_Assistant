import 'package:equatable/equatable.dart';
import 'package:ai_chat_assistant/domain/entities/ai_provider.dart';

/// Base class for all settings-related states.
///
/// Extends [Equatable] for value-based equality, enabling the BLoC
/// to avoid unnecessary widget rebuilds when state hasn't changed.
abstract class SettingsState extends Equatable {
  /// Creates a [SettingsState].
  const SettingsState();

  @override
  List<Object?> get props => [];
}

/// The initial state before settings have been loaded.
///
/// Emitted when the settings BLoC is first created.
class SettingsInitial extends SettingsState {
  /// Creates a [SettingsInitial] state.
  const SettingsInitial();
}

/// Indicates that settings are being loaded from storage.
///
/// The UI should show a loading indicator while in this state.
class SettingsLoading extends SettingsState {
  /// Creates a [SettingsLoading] state.
  const SettingsLoading();
}

/// Settings have been successfully loaded from storage.
///
/// Contains the current [provider] configuration (may be null if no
/// provider has been configured yet) and the [isDarkMode] preference.
class SettingsLoaded extends SettingsState {
  /// The currently configured AI provider, or null if not yet configured.
  final AIProvider? provider;

  /// Whether dark mode is enabled.
  final bool isDarkMode;

  /// Creates a [SettingsLoaded] state with the given [provider] and [isDarkMode].
  const SettingsLoaded({this.provider, this.isDarkMode = false});

  @override
  List<Object?> get props => [provider, isDarkMode];
}

/// Settings have been successfully saved to storage.
///
/// Carries the saved [provider] and current [isDarkMode] preference
/// so the UI can confirm the save and continue displaying current values.
class SettingsSaved extends SettingsState {
  /// The successfully saved AI provider configuration.
  final AIProvider provider;

  /// Whether dark mode is enabled.
  final bool isDarkMode;

  /// Creates a [SettingsSaved] state with the given [provider] and [isDarkMode].
  const SettingsSaved({required this.provider, this.isDarkMode = false});

  @override
  List<Object?> get props => [provider, isDarkMode];
}

/// An error occurred while loading or saving settings.
///
/// Carries the error [message], the current [provider] (if available),
/// and the [isDarkMode] preference so the UI can continue rendering
/// the form alongside the error notification.
class SettingsError extends SettingsState {
  /// A human-readable error description.
  final String message;

  /// The current AI provider configuration, if available.
  final AIProvider? provider;

  /// Whether dark mode is enabled.
  final bool isDarkMode;

  /// Creates a [SettingsError] state with the given [message],
  /// optional [provider], and [isDarkMode].
  const SettingsError({
    required this.message,
    this.provider,
    this.isDarkMode = false,
  });

  @override
  List<Object?> get props => [message, provider, isDarkMode];
}
