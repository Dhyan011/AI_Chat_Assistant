import 'package:equatable/equatable.dart';

/// Represents the configuration for an AI provider.
///
/// Stores the provider name, API endpoint, model identifier, and the
/// secret API key used for authentication.
class AIProvider extends Equatable {
  /// Unique identifier for this provider configuration.
  final String id;

  /// Human-readable name of the provider (e.g. 'OpenAI', 'Google Gemini').
  final String providerName;

  /// The base URL of the provider's API endpoint.
  final String baseUrl;

  /// The model identifier to use (e.g. 'gpt-3.5-turbo', 'gemini-pro').
  final String model;

  /// The secret API key for authenticating with the provider.
  final String apiKey;

  /// Creates an [AIProvider] with the given properties.
  const AIProvider({
    required this.id,
    required this.providerName,
    required this.baseUrl,
    required this.model,
    required this.apiKey,
  });

  /// Returns a copy of this [AIProvider] with the given fields replaced.
  AIProvider copyWith({
    String? id,
    String? providerName,
    String? baseUrl,
    String? model,
    String? apiKey,
  }) {
    return AIProvider(
      id: id ?? this.id,
      providerName: providerName ?? this.providerName,
      baseUrl: baseUrl ?? this.baseUrl,
      model: model ?? this.model,
      apiKey: apiKey ?? this.apiKey,
    );
  }

  @override
  List<Object?> get props => [id, providerName, baseUrl, model, apiKey];
}
