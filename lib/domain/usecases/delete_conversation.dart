import '../repositories/conversation_repository.dart';
import '../repositories/message_repository.dart';

/// Deletes a conversation and all of its associated messages.
///
/// This use case coordinates between the [ConversationRepository] and
/// [MessageRepository] to ensure both the conversation record and its
/// messages are removed atomically.
class DeleteConversation {
  final ConversationRepository _conversationRepository;
  final MessageRepository _messageRepository;

  /// Creates a [DeleteConversation] use case with the required repositories.
  const DeleteConversation(
    ConversationRepository conversationRepository,
    MessageRepository messageRepository,
  )   : _conversationRepository = conversationRepository,
        _messageRepository = messageRepository;

  /// Executes the use case, deleting the conversation with the given [id]
  /// and all of its messages.
  Future<void> call(String id) async {
    await _messageRepository.deleteMessagesByConversationId(id);
    await _conversationRepository.deleteConversation(id);
  }
}
