import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ai_chat_assistant/domain/entities/ai_provider.dart';
import 'package:ai_chat_assistant/presentation/blocs/settings/settings_bloc.dart';
import 'package:ai_chat_assistant/presentation/blocs/settings/settings_event.dart';
import 'package:ai_chat_assistant/presentation/blocs/settings/settings_state.dart';

/// Quick-fill preset for popular AI providers.
class _ProviderPreset {
  final String label;
  final String providerName;
  final String baseUrl;
  final IconData icon;

  const _ProviderPreset({
    required this.label,
    required this.providerName,
    required this.baseUrl,
    required this.icon,
  });
}

/// Provider presets for one-tap configuration.
const List<_ProviderPreset> _presets = [
  _ProviderPreset(
    label: 'OpenAI',
    providerName: 'OpenAI',
    baseUrl: 'https://api.openai.com/v1',
    icon: Icons.auto_awesome,
  ),
  _ProviderPreset(
    label: 'Gemini',
    providerName: 'Google Gemini',
    baseUrl: 'https://generativelanguage.googleapis.com/v1beta',
    icon: Icons.diamond_outlined,
  ),
  _ProviderPreset(
    label: 'OpenRouter',
    providerName: 'OpenRouter',
    baseUrl: 'https://openrouter.ai/api/v1',
    icon: Icons.router_outlined,
  ),
  _ProviderPreset(
    label: 'LM Studio',
    providerName: 'LM Studio',
    baseUrl: 'http://localhost:1234/v1',
    icon: Icons.computer_outlined,
  ),
];

/// Settings screen for configuring AI provider and app appearance.
///
/// Provides form fields for the provider name, base URL, API key, and
/// model name. Includes quick-fill chips for popular providers (OpenAI,
/// Gemini, OpenRouter, LM Studio) and a dark mode toggle. Validates
/// all required fields before saving and shows SnackBar confirmations.
class SettingsScreen extends StatefulWidget {
  /// Creates a [SettingsScreen].
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _providerNameController = TextEditingController();
  final _baseUrlController = TextEditingController();
  final _apiKeyController = TextEditingController();
  final _modelController = TextEditingController();

  bool _obscureApiKey = true;
  bool _controllersInitialized = false;

  @override
  void initState() {
    super.initState();
    context.read<SettingsBloc>().add(const LoadSettingsEvent());
  }

  @override
  void dispose() {
    _providerNameController.dispose();
    _baseUrlController.dispose();
    _apiKeyController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  /// Populates the form controllers from the loaded provider settings.
  void _initializeControllers(AIProvider? provider) {
    if (_controllersInitialized) return;
    _controllersInitialized = true;

    if (provider != null) {
      _providerNameController.text = provider.name;
      _baseUrlController.text = provider.baseUrl;
      _apiKeyController.text = provider.apiKey;
      _modelController.text = provider.model;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: false,
      ),
      body: BlocConsumer<SettingsBloc, SettingsState>(
        listener: (context, state) {
          if (state is SettingsSaved) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: const Row(
                    children: [
                      Icon(Icons.check_circle_outline_rounded,
                          color: Colors.white, size: 20),
                      SizedBox(width: 10),
                      Text('Settings saved successfully'),
                    ],
                  ),
                  backgroundColor: Colors.green.shade600,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  margin: const EdgeInsets.all(16),
                ),
              );
          } else if (state is SettingsError) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.error_outline_rounded,
                          color: colorScheme.onError, size: 20),
                      const SizedBox(width: 10),
                      Expanded(child: Text(state.message)),
                    ],
                  ),
                  backgroundColor: colorScheme.error,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  margin: const EdgeInsets.all(16),
                ),
              );
          }
        },
        builder: (context, state) {
          if (state is SettingsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // Extract current values from any non-loading state.
          AIProvider? provider;
          bool isDarkMode = false;

          if (state is SettingsLoaded) {
            provider = state.provider;
            isDarkMode = state.isDarkMode;
          } else if (state is SettingsSaved) {
            provider = state.provider;
            isDarkMode = state.isDarkMode;
          } else if (state is SettingsError) {
            provider = state.provider;
            isDarkMode = state.isDarkMode;
          }

          _initializeControllers(provider);

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section: AI Provider Configuration.
                  _buildSectionHeader(
                    theme,
                    colorScheme,
                    icon: Icons.psychology_outlined,
                    title: 'AI Provider Configuration',
                  ),
                  const SizedBox(height: 20),

                  // Quick-fill presets.
                  Text(
                    'Quick Setup',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildPresetChips(colorScheme),
                  const SizedBox(height: 24),

                  // Provider name field.
                  _buildTextField(
                    controller: _providerNameController,
                    label: 'Provider Name',
                    hint: 'e.g. OpenAI',
                    icon: Icons.business_outlined,
                    validator: _requiredValidator('Provider name'),
                  ),
                  const SizedBox(height: 16),

                  // Base URL field.
                  _buildTextField(
                    controller: _baseUrlController,
                    label: 'Base URL',
                    hint: 'e.g. https://api.openai.com/v1',
                    icon: Icons.link_outlined,
                    keyboardType: TextInputType.url,
                    validator: _requiredValidator('Base URL'),
                  ),
                  const SizedBox(height: 16),

                  // API key field.
                  _buildTextField(
                    controller: _apiKeyController,
                    label: 'API Key',
                    hint: 'Enter your API key',
                    icon: Icons.key_outlined,
                    obscureText: _obscureApiKey,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureApiKey
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() => _obscureApiKey = !_obscureApiKey);
                      },
                    ),
                    validator: _requiredValidator('API key'),
                  ),
                  const SizedBox(height: 16),

                  // Model name field.
                  _buildTextField(
                    controller: _modelController,
                    label: 'Model Name',
                    hint: 'e.g. gpt-4o-mini',
                    icon: Icons.model_training_outlined,
                    validator: _requiredValidator('Model name'),
                  ),
                  const SizedBox(height: 32),

                  // Divider.
                  Divider(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 24),

                  // Section: Appearance.
                  _buildSectionHeader(
                    theme,
                    colorScheme,
                    icon: Icons.palette_outlined,
                    title: 'Appearance',
                  ),
                  const SizedBox(height: 16),

                  // Dark mode toggle.
                  Container(
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: SwitchListTile(
                      title: Text(
                        'Dark Mode',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Text(
                        isDarkMode
                            ? 'Dark theme enabled'
                            : 'Light theme enabled',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color:
                              colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                      secondary: Icon(
                        isDarkMode
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                        color: colorScheme.primary,
                      ),
                      value: isDarkMode,
                      onChanged: (value) {
                        context.read<SettingsBloc>().add(
                              ToggleDarkModeEvent(isDarkMode: value),
                            );
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Divider.
                  Divider(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 24),

                  // Save button.
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: _saveSettings,
                      icon: const Icon(Icons.save_outlined, size: 20),
                      label: const Text('Save Settings'),
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Builds a styled section header with an icon and title.
  Widget _buildSectionHeader(
    ThemeData theme,
    ColorScheme colorScheme, {
    required IconData icon,
    required String title,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: colorScheme.primary),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  /// Builds the row of quick-fill preset chips.
  Widget _buildPresetChips(ColorScheme colorScheme) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _presets.map((preset) {
        final isActive =
            _baseUrlController.text == preset.baseUrl;

        return ActionChip(
          avatar: Icon(
            preset.icon,
            size: 16,
            color: isActive ? colorScheme.onPrimary : colorScheme.primary,
          ),
          label: Text(preset.label),
          labelStyle: TextStyle(
            color: isActive
                ? colorScheme.onPrimary
                : colorScheme.onSurface,
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
          backgroundColor: isActive
              ? colorScheme.primary
              : colorScheme.surfaceContainerHighest,
          side: BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          onPressed: () {
            setState(() {
              _providerNameController.text = preset.providerName;
              _baseUrlController.text = preset.baseUrl;
            });
          },
        );
      }).toList(),
    );
  }

  /// Builds a styled [TextFormField] with consistent decoration.
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSurface,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 20),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: colorScheme.outlineVariant,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: colorScheme.primary,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.error),
        ),
        filled: true,
        fillColor:
            colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  /// Creates a required field validator with the given [fieldName].
  String? Function(String?) _requiredValidator(String fieldName) {
    return (value) {
      if (value == null || value.trim().isEmpty) {
        return '$fieldName is required';
      }
      return null;
    };
  }

  /// Validates the form and dispatches [SaveSettingsEvent].
  void _saveSettings() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final provider = AIProvider(
      name: _providerNameController.text.trim(),
      baseUrl: _baseUrlController.text.trim(),
      apiKey: _apiKeyController.text.trim(),
      model: _modelController.text.trim(),
    );

    context.read<SettingsBloc>().add(SaveSettingsEvent(provider: provider));
  }
}
