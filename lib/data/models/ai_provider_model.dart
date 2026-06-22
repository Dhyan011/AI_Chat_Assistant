import 'package:ai_chat_assistant/domain/entities/ai_provider.dart';

/// Data model for [AIProvider] that handles serialization to and from
/// SQLite-compatible maps.
///
/// Stores the configuration for an AI provider including connection details
/// and the API key required for authentication.
class AIProviderModel {
  /// The unique identifier for the provider configuration.
  final String id;

  /// The human-readable name of the provider (e.g. 'OpenAI', 'Gemini').
  final String providerName;

  /// The base URL for the provider's API endpoint.
  final String baseUrl;

  /// The model identifier to use (e.g. 'gpt-4', 'gemini-pro').
  final String model;

  /// The API key for authenticating requests to the provider.
  final String apiKey;

  /// Creates an [AIProviderModel] with the given fields.
  const AIProviderModel({
    required this.id,
    required this.providerName,
    required this.baseUrl,
    required this.model,
    required this.apiKey,
  });

  /// Converts this model to a SQLite-compatible map.
  ///
  /// Column names use snake_case to follow SQLite conventions.
  Map<String, dynamic> toJson() => {
        'id': id,
        'provider_name': providerName,
        'base_url': baseUrl,
        'model': model,
        'api_key': apiKey,
      };

  /// Creates an [AIProviderModel] from a SQLite row map.
  ///
  /// Expects snake_case column names (`provider_name`, `base_url`, `api_key`).
  factory AIProviderModel.fromJson(Map<String, dynamic> json) =>
      AIProviderModel(
        id: json['id'] as String,
        providerName: json['provider_name'] as String,
        baseUrl: json['base_url'] as String,
        model: json['model'] as String,
        apiKey: json['api_key'] as String,
      );

  /// Converts this data model to a domain [AIProvider] entity.
  AIProvider toEntity() => AIProvider(
        id: id,
        providerName: providerName,
        baseUrl: baseUrl,
        model: model,
        apiKey: apiKey,
      );

  /// Creates an [AIProviderModel] from a domain [AIProvider] entity.
  factory AIProviderModel.fromEntity(AIProvider entity) => AIProviderModel(
        id: entity.id,
        providerName: entity.providerName,
        baseUrl: entity.baseUrl,
        model: entity.model,
        apiKey: entity.apiKey,
      );
}
