import '../entities/ai_provider.dart';
import '../entities/message.dart';

/// Contract for communicating with an AI chat completion API.
///
/// Implementations handle HTTP requests, authentication headers,
/// and response parsing for a specific provider.
abstract class AIRepository {
  /// Sends the conversation [messages] to the given [provider] and returns
  /// the assistant's reply as a plain text string.
  ///
  /// Throws domain-specific exceptions (e.g. [NetworkException],
  /// [AuthenticationException]) on failure.
  Future<String> sendMessage(List<Message> messages, AIProvider provider);
}
