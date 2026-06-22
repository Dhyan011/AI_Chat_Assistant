import '../entities/conversation.dart';
import '../repositories/conversation_repository.dart';

/// Retrieves all conversations from storage.
///
/// Returns a list of [Conversation] entities ordered by most recently
/// updated first.
class GetConversations {
  final ConversationRepository _repository;

  /// Creates a [GetConversations] use case with the given [repository].
  const GetConversations(ConversationRepository repository)
      : _repository = repository;

  /// Executes the use case and returns all conversations.
  Future<List<Conversation>> call() {
    return _repository.getAllConversations();
  }
}
