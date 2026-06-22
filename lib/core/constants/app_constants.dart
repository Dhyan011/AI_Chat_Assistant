/// Application-wide constants for database tables, provider configs,
/// error messages, UI strings, and settings keys.
class AppConstants {
  const AppConstants._();

  // ──────────────────────────────────────────────
  // Database Table Names
  // ──────────────────────────────────────────────

  /// SQLite table name for conversations.
  static const String tableConversations = 'conversations';

  /// SQLite table name for messages.
  static const String tableMessages = 'messages';

  /// SQLite table name for AI provider configurations.
  static const String tableAiProviders = 'ai_providers';

  /// SQLite table name for application settings.
  static const String tableAppSettings = 'app_settings';

  // ──────────────────────────────────────────────
  // Default Provider Values
  // ──────────────────────────────────────────────

  /// The default model to use when no model is specified.
  static const String defaultModel = 'gpt-3.5-turbo';

  /// The default base URL for the AI provider.
  static const String defaultBaseUrl = 'https://api.openai.com/v1';

  /// The default provider name.
  static const String defaultProviderName = 'OpenAI';

  // ──────────────────────────────────────────────
  // Quick-Fill Provider Configurations
  // ──────────────────────────────────────────────

  /// Pre-configured provider templates for quick setup.
  static const List<Map<String, String>> quickFillProviders = [
    {
      'providerName': 'OpenAI',
      'baseUrl': 'https://api.openai.com/v1',
    },
    {
      'providerName': 'Google Gemini',
      'baseUrl': 'https://generativelanguage.googleapis.com/v1beta',
    },
    {
      'providerName': 'OpenRouter',
      'baseUrl': 'https://openrouter.ai/api/v1',
    },
    {
      'providerName': 'LM Studio',
      'baseUrl': 'http://localhost:1234/v1',
    },
  ];

  // ──────────────────────────────────────────────
  // Error Messages
  // ──────────────────────────────────────────────

  /// Error message for network connectivity issues.
  static const String errorNetwork =
      'No internet connection. Please check your network.';

  /// Error message for invalid API key / authentication failure.
  static const String errorAuthentication =
      'Invalid API key. Please check your settings.';

  /// Error message when the provider rate-limits the client.
  static const String errorRateLimit =
      'Rate limit reached. Please wait a moment before trying again.';

  /// Error message when the server takes too long to respond.
  static const String errorServerTimeout =
      'Request timed out. The server took too long to respond.';

  /// Error message for unexpected/malformed provider responses.
  static const String errorInvalidResponse =
      'Unexpected response from the AI provider.';

  /// Error message for local storage failures.
  static const String errorLocalStorage = 'Failed to save data locally.';

  // ──────────────────────────────────────────────
  // UI Strings
  // ──────────────────────────────────────────────

  /// The main application title shown in the app bar and elsewhere.
  static const String appTitle = 'AI Chat Assistant';

  /// Placeholder text shown in the message input field.
  static const String messageHint = 'Type a message…';

  /// Label for the new conversation action.
  static const String newConversation = 'New Conversation';

  /// Default title for a newly created conversation.
  static const String defaultConversationTitle = 'New Chat';

  /// Label for the settings screen.
  static const String settings = 'Settings';

  /// Label for the dark mode toggle.
  static const String darkMode = 'Dark Mode';

  /// Label for the delete confirmation dialog.
  static const String deleteConfirmation =
      'Are you sure you want to delete this conversation?';

  /// Label shown when there are no conversations yet.
  static const String noConversations = 'No conversations yet';

  /// Label shown when there are no messages in a conversation.
  static const String noMessages = 'Start a conversation…';

  // ──────────────────────────────────────────────
  // Settings Keys
  // ──────────────────────────────────────────────

  /// Settings key for the dark mode preference.
  static const String keyDarkMode = 'dark_mode';

  /// Settings key for the currently active AI provider ID.
  static const String keyActiveProviderId = 'active_provider_id';
}
