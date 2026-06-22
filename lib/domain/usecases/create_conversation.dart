import '../entities/conversation.dart';
import '../repositories/conversation_repository.dart';

/// Creates and persists a new conversation.
class CreateConversation {
  final ConversationRepository _repository;

  /// Creates a [CreateConversation] use case with the given [repository].
  const CreateConversation(ConversationRepository repository)
      : _repository = repository;

  /// Executes the use case, persisting the given [conversation].
  Future<void> call(Conversation conversation) {
    return _repository.createConversation(conversation);
  }
}
