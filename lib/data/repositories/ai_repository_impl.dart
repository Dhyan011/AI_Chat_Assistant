import 'package:ai_chat_assistant/core/errors/app_exceptions.dart';
import 'package:ai_chat_assistant/data/datasources/remote/ai_remote_datasource.dart';
import 'package:ai_chat_assistant/data/models/ai_provider_model.dart';
import 'package:ai_chat_assistant/data/models/message_model.dart';
import 'package:ai_chat_assistant/domain/entities/ai_provider.dart';
import 'package:ai_chat_assistant/domain/entities/message.dart';
import 'package:ai_chat_assistant/domain/repositories/ai_repository.dart';

/// Concrete implementation of [AiRepository] that delegates network
/// communication to [AiRemoteDataSource].
///
/// Handles the translation between domain entities and data models,
/// and ensures all errors are surfaced as [AppException] subtypes.
class AiRepositoryImpl implements AiRepository {
  /// The remote datasource used for AI API communication.
  final AiRemoteDataSource _remoteDataSource;

  /// Creates an [AiRepositoryImpl] with the given [remoteDataSource].
  AiRepositoryImpl({
    required AiRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  /// Sends the conversation [messages] to the AI [provider] and returns
  /// the generated response text.
  ///
  /// Converts domain [Message] entities and [AIProvider] to their
  /// corresponding data models before delegating to the remote datasource.
  @override
  Future<String> sendMessage(
    List<Message> messages,
    AIProvider provider,
  ) async {
    try {
      final messageModels =
          messages.map((m) => MessageModel.fromEntity(m)).toList();
      final providerModel = AIProviderModel.fromEntity(provider);
      return await _remoteDataSource.sendMessage(
        messageModels,
        providerModel,
      );
    } on AppException {
      rethrow;
    } catch (e) {
      throw InvalidResponseException(
        'Failed to send message: ${e.toString()}',
      );
    }
  }
}
