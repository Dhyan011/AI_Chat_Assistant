import 'package:equatable/equatable.dart';
import 'package:ai_chat_assistant/domain/entities/ai_provider.dart';

/// Base class for all settings-related events.
///
/// Extends [Equatable] to enable value-based equality comparisons,
/// ensuring the BLoC can accurately detect duplicate events.
abstract class SettingsEvent extends Equatable {
  /// Creates a [SettingsEvent].
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load the current AI provider settings and dark mode preference.
///
/// Dispatched when the settings screen is first opened to populate
/// form fields with existing configuration.
class LoadSettingsEvent extends SettingsEvent {
  /// Creates a [LoadSettingsEvent].
  const LoadSettingsEvent();
}

/// Event to persist updated AI provider settings.
///
/// The [provider] contains the full provider configuration including
/// name, base URL, API key, and model name.
class SaveSettingsEvent extends SettingsEvent {
  /// The AI provider configuration to save.
  final AIProvider provider;

  /// Creates a [SaveSettingsEvent] with the given [provider].
  const SaveSettingsEvent({required this.provider});

  @override
  List<Object?> get props => [provider];
}

/// Event to load the current dark mode preference.
///
/// Dispatched independently from [LoadSettingsEvent] when only
/// the theme preference is needed (e.g., at app startup).
class LoadDarkModeEvent extends SettingsEvent {
  /// Creates a [LoadDarkModeEvent].
  const LoadDarkModeEvent();
}

/// Event to toggle the dark mode preference.
///
/// When [isDarkMode] is true, the app switches to dark theme;
/// when false, it switches to light theme.
class ToggleDarkModeEvent extends SettingsEvent {
  /// Whether dark mode should be enabled.
  final bool isDarkMode;

  /// Creates a [ToggleDarkModeEvent] with the given [isDarkMode] value.
  const ToggleDarkModeEvent({required this.isDarkMode});

  @override
  List<Object?> get props => [isDarkMode];
}
