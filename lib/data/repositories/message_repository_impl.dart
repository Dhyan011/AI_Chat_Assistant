import 'package:ai_chat_assistant/core/errors/app_exceptions.dart';
import 'package:ai_chat_assistant/data/datasources/local/message_local_datasource.dart';
import 'package:ai_chat_assistant/data/models/message_model.dart';
import 'package:ai_chat_assistant/domain/entities/message.dart';
import 'package:ai_chat_assistant/domain/repositories/message_repository.dart';

/// Concrete implementation of [MessageRepository] that delegates
/// persistence to [MessageLocalDataSource].
///
/// Handles the translation between domain [Message] entities and
/// data [MessageModel] objects, and ensures all errors are surfaced
/// as [AppException] subtypes.
class MessageRepositoryImpl implements MessageRepository {
  /// The local datasource used for message persistence.
  final MessageLocalDataSource _localDataSource;

  /// Creates a [MessageRepositoryImpl] with the given [localDataSource].
  MessageRepositoryImpl({
    required MessageLocalDataSource localDataSource,
  }) : _localDataSource = localDataSource;

  /// Returns all messages for the given [conversationId], ordered by
  /// timestamp ascending (oldest first).
  @override
  Future<List<Message>> getMessagesByConversationId(
    String conversationId,
  ) async {
    try {
      final models =
          await _localDataSource.getMessagesByConversationId(conversationId);
      return models.map((model) => model.toEntity()).toList();
    } on AppException {
      rethrow;
    } catch (e) {
      throw LocalStorageException(
        'Failed to get messages: ${e.toString()}',
      );
    }
  }

  /// Inserts a new message into persistent storage.
  @override
  Future<void> insertMessage(Message message) async {
    try {
      final model = MessageModel.fromEntity(message);
      await _localDataSource.insertMessage(model);
    } on AppException {
      rethrow;
    } catch (e) {
      throw LocalStorageException(
        'Failed to insert message: ${e.toString()}',
      );
    }
  }

  /// Deletes all messages belonging to the given [conversationId].
  @override
  Future<void> deleteMessagesByConversationId(String conversationId) async {
    try {
      await _localDataSource.deleteMessagesByConversationId(conversationId);
    } on AppException {
      rethrow;
    } catch (e) {
      throw LocalStorageException(
        'Failed to delete messages: ${e.toString()}',
      );
    }
  }
}
