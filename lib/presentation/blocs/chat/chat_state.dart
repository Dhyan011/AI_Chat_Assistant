import 'package:equatable/equatable.dart';
import 'package:ai_chat_assistant/domain/entities/message.dart';

/// Base class for all chat-related states.
///
/// Extends [Equatable] for value-based equality, enabling the BLoC
/// to avoid unnecessary widget rebuilds when state hasn't changed.
abstract class ChatState extends Equatable {
  /// Creates a [ChatState].
  const ChatState();

  @override
  List<Object?> get props => [];
}

/// The initial state before any messages have been loaded.
///
/// Emitted when the chat BLoC is first created or after a [ClearChatEvent].
class ChatInitial extends ChatState {
  /// Creates a [ChatInitial] state.
  const ChatInitial();
}

/// Indicates that a chat operation is in progress.
///
/// Carries the current [messages] so the UI can continue displaying
/// them while showing a loading/typing indicator. This state is emitted
/// after a user sends a message and while awaiting the AI response.
class ChatLoading extends ChatState {
  /// The current list of messages to display while loading.
  final List<Message> messages;

  /// Creates a [ChatLoading] state with the given [messages].
  const ChatLoading({required this.messages});

  @override
  List<Object?> get props => [messages];
}

/// The chat has been successfully loaded with messages.
///
/// Emitted after messages are fetched from the database or after
/// a new AI response has been received and persisted.
class ChatLoaded extends ChatState {
  /// The complete list of messages in this conversation.
  final List<Message> messages;

  /// Creates a [ChatLoaded] state with the given [messages].
  const ChatLoaded({required this.messages});

  @override
  List<Object?> get props => [messages];
}

/// An error occurred during a chat operation.
///
/// Carries the error [message] for display and the existing [messages]
/// so the UI can continue rendering the conversation history alongside
/// the error notification.
class ChatError extends ChatState {
  /// A human-readable error description.
  final String message;

  /// The existing messages to continue displaying.
  final List<Message> messages;

  /// Creates a [ChatError] state with the given [message] and optional [messages].
  const ChatError({required this.message, this.messages = const []});

  @override
  List<Object?> get props => [message, messages];
}
