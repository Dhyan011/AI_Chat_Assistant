import '../entities/message.dart';
import '../repositories/message_repository.dart';

/// Persists a new message to storage.
class AddMessage {
  final MessageRepository _repository;

  /// Creates an [AddMessage] use case with the given [repository].
  const AddMessage(MessageRepository repository) : _repository = repository;

  /// Executes the use case, persisting the given [message].
  Future<void> call(Message message) {
    return _repository.addMessage(message);
  }
}
