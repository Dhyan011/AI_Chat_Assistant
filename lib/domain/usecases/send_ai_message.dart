import '../entities/ai_provider.dart';
import '../entities/message.dart';
import '../repositories/ai_repository.dart';

/// Sends a list of messages to an AI provider and returns the response.
///
/// This use case encapsulates the interaction with the AI chat completion
/// API, delegating the actual HTTP communication to [AIRepository].
class SendAiMessage {
  final AIRepository _repository;

  /// Creates a [SendAiMessage] use case with the given [repository].
  const SendAiMessage(AIRepository repository) : _repository = repository;

  /// Executes the use case, sending [messages] to [provider] and returning
  /// the assistant's reply as a plain text string.
  Future<String> call(List<Message> messages, AIProvider provider) {
    return _repository.sendMessage(messages, provider);
  }
}
