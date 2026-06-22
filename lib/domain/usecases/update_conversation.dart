import '../entities/conversation.dart';
import '../repositories/conversation_repository.dart';

/// Updates an existing conversation in storage.
class UpdateConversation {
  final ConversationRepository _repository;

  /// Creates an [UpdateConversation] use case with the given [repository].
  const UpdateConversation(ConversationRepository repository)
      : _repository = repository;

  /// Executes the use case, updating the given [conversation].
  Future<void> call(Conversation conversation) {
    return _repository.updateConversation(conversation);
  }
}
