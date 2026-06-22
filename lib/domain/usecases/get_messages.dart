import '../entities/message.dart';
import '../repositories/message_repository.dart';

/// Retrieves all messages for a specific conversation.
///
/// Returns a list of [Message] entities ordered by timestamp ascending.
class GetMessages {
  final MessageRepository _repository;

  /// Creates a [GetMessages] use case with the given [repository].
  const GetMessages(MessageRepository repository) : _repository = repository;

  /// Executes the use case, returning all messages for the given
  /// [conversationId].
  Future<List<Message>> call(String conversationId) {
    return _repository.getMessagesByConversationId(conversationId);
  }
}
