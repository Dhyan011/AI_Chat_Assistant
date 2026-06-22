import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ai_chat_assistant/core/errors/app_exceptions.dart';
import 'package:ai_chat_assistant/domain/entities/ai_provider.dart';
import 'package:ai_chat_assistant/domain/usecases/get_settings.dart';
import 'package:ai_chat_assistant/domain/usecases/save_settings.dart';
import 'package:ai_chat_assistant/domain/usecases/get_dark_mode.dart';
import 'package:ai_chat_assistant/domain/usecases/save_dark_mode.dart';

import 'settings_event.dart';
import 'settings_state.dart';

/// BLoC that manages AI provider settings and appearance preferences.
///
/// Handles loading and saving the AI provider configuration (name, base URL,
/// API key, model) and the dark mode toggle. Validates provider fields
/// before persisting to ensure a valid configuration.
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  /// Use case to retrieve the saved AI provider configuration.
  final GetSettings _getSettings;

  /// Use case to persist AI provider configuration.
  final SaveSettings _saveSettings;

  /// Use case to retrieve the dark mode preference.
  final GetDarkMode _getDarkMode;

  /// Use case to persist the dark mode preference.
  final SaveDarkMode _saveDarkMode;

  /// Creates a [SettingsBloc] with the required use cases.
  ///
  /// All use cases are injected via constructor for testability.
  SettingsBloc({
    required GetSettings getSettings,
    required SaveSettings saveSettings,
    required GetDarkMode getDarkMode,
    required SaveDarkMode saveDarkMode,
  })  : _getSettings = getSettings,
        _saveSettings = saveSettings,
        _getDarkMode = getDarkMode,
        _saveDarkMode = saveDarkMode,
        super(const SettingsInitial()) {
    on<LoadSettingsEvent>(_onLoadSettings);
    on<SaveSettingsEvent>(_onSaveSettings);
    on<LoadDarkModeEvent>(_onLoadDarkMode);
    on<ToggleDarkModeEvent>(_onToggleDarkMode);
  }

  /// Handles [LoadSettingsEvent] by loading both provider config and dark mode.
  ///
  /// Either or both may be null/false if not previously configured.
  Future<void> _onLoadSettings(
    LoadSettingsEvent event,
    Emitter<SettingsState> emit,
  ) async {
    emit(const SettingsLoading());
    try {
      final provider = await _getSettings();
      final isDarkMode = await _getDarkMode();
      emit(SettingsLoaded(provider: provider, isDarkMode: isDarkMode));
    } on AppException catch (e) {
      emit(SettingsError(message: e.message));
    } catch (e) {
      emit(SettingsError(
        message: 'Failed to load settings: ${e.toString()}',
      ));
    }
  }

  /// Handles [SaveSettingsEvent] by validating and persisting provider config.
  ///
  /// Validates that baseUrl, apiKey, and model are non-empty before saving.
  /// On success, emits [SettingsSaved]; on validation failure, emits
  /// [SettingsError] with the current provider to keep form values.
  Future<void> _onSaveSettings(
    SaveSettingsEvent event,
    Emitter<SettingsState> emit,
  ) async {
    final currentDarkMode = _currentDarkMode;

    // Validate required fields.
    if (event.provider.baseUrl.trim().isEmpty) {
      emit(SettingsError(
        message: 'Base URL is required.',
        provider: event.provider,
        isDarkMode: currentDarkMode,
      ));
      return;
    }
    if (event.provider.apiKey.trim().isEmpty) {
      emit(SettingsError(
        message: 'API Key is required.',
        provider: event.provider,
        isDarkMode: currentDarkMode,
      ));
      return;
    }
    if (event.provider.model.trim().isEmpty) {
      emit(SettingsError(
        message: 'Model name is required.',
        provider: event.provider,
        isDarkMode: currentDarkMode,
      ));
      return;
    }

    try {
      await _saveSettings(event.provider);
      emit(SettingsSaved(
        provider: event.provider,
        isDarkMode: currentDarkMode,
      ));
    } on AppException catch (e) {
      emit(SettingsError(
        message: e.message,
        provider: event.provider,
        isDarkMode: currentDarkMode,
      ));
    } catch (e) {
      emit(SettingsError(
        message: 'Failed to save settings: ${e.toString()}',
        provider: event.provider,
        isDarkMode: currentDarkMode,
      ));
    }
  }

  /// Handles [LoadDarkModeEvent] by loading only the dark mode preference.
  Future<void> _onLoadDarkMode(
    LoadDarkModeEvent event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      final isDarkMode = await _getDarkMode();
      final currentProvider = _currentProvider;
      emit(SettingsLoaded(provider: currentProvider, isDarkMode: isDarkMode));
    } catch (e) {
      // Silently default to light mode on error.
      emit(SettingsLoaded(provider: _currentProvider, isDarkMode: false));
    }
  }

  /// Handles [ToggleDarkModeEvent] by persisting the preference and emitting.
  Future<void> _onToggleDarkMode(
    ToggleDarkModeEvent event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      await _saveDarkMode(event.isDarkMode);
      emit(SettingsLoaded(
        provider: _currentProvider,
        isDarkMode: event.isDarkMode,
      ));
    } on AppException catch (e) {
      emit(SettingsError(
        message: e.message,
        provider: _currentProvider,
        isDarkMode: !event.isDarkMode,
      ));
    } catch (e) {
      emit(SettingsError(
        message: 'Failed to save theme preference.',
        provider: _currentProvider,
        isDarkMode: !event.isDarkMode,
      ));
    }
  }

  /// Extracts the current dark mode value from the active state.
  bool get _currentDarkMode {
    final currentState = state;
    if (currentState is SettingsLoaded) return currentState.isDarkMode;
    if (currentState is SettingsSaved) return currentState.isDarkMode;
    if (currentState is SettingsError) return currentState.isDarkMode;
    return false;
  }

  /// Extracts the current provider from the active state.
  AIProvider? get _currentProvider {
    final currentState = state;
    if (currentState is SettingsLoaded) return currentState.provider;
    if (currentState is SettingsSaved) return currentState.provider;
    if (currentState is SettingsError) return currentState.provider;
    return null;
  }
}
