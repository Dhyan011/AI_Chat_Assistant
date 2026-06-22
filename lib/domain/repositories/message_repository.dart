import '../entities/message.dart';

/// Contract for persisting and retrieving [Message] entities.
///
/// Implementations may use SQLite, Hive, or any other storage backend.
abstract class MessageRepository {
  /// Returns all messages belonging to the conversation with [conversationId],
  /// ordered by timestamp ascending.
  Future<List<Message>> getMessagesByConversationId(String conversationId);

  /// Persists a new [message] to storage.
  Future<void> addMessage(Message message);

  /// Removes all messages belonging to the conversation with [conversationId].
  Future<void> deleteMessagesByConversationId(String conversationId);
}
