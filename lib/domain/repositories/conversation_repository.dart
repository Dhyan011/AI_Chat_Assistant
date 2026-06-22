import '../entities/conversation.dart';

/// Contract for persisting and retrieving [Conversation] entities.
///
/// Implementations may use SQLite, Hive, or any other storage backend.
abstract class ConversationRepository {
  /// Returns all conversations ordered by most recently updated first.
  Future<List<Conversation>> getAllConversations();

  /// Returns the [Conversation] with the given [id], or `null` if not found.
  Future<Conversation?> getConversationById(String id);

  /// Persists a new [conversation] to storage.
  Future<void> createConversation(Conversation conversation);

  /// Removes the conversation with the given [id] from storage.
  Future<void> deleteConversation(String id);

  /// Updates an existing [conversation] in storage.
  Future<void> updateConversation(Conversation conversation);
}
