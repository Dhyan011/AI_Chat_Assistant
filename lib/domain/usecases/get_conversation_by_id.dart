import '../entities/conversation.dart';
import '../repositories/conversation_repository.dart';

/// Retrieves a specific conversation by its ID.
class GetConversationById {
  final ConversationRepository _repository;

  /// Creates a [GetConversationById] use case with the given [repository].
  const GetConversationById(ConversationRepository repository)
      : _repository = repository;

  /// Executes the use case, returning the conversation with the given [id],
  /// or `null` if not found.
  Future<Conversation?> call(String id) {
    return _repository.getConversationById(id);
  }
}
