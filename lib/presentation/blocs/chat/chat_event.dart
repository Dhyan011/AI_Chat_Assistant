import 'package:equatable/equatable.dart';

/// Base class for all chat-related events.
///
/// Extends [Equatable] to enable value-based equality comparisons,
/// ensuring the BLoC can accurately detect duplicate events.
abstract class ChatEvent extends Equatable {
  /// Creates a [ChatEvent].
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

/// Event to send a user message within a conversation.
///
/// Triggers the full send-and-receive cycle: persists the user message,
/// sends it to the AI provider, and persists the AI response.
class SendMessageEvent extends ChatEvent {
  /// The text content of the message to send.
  final String content;

  /// The ID of the conversation this message belongs to.
  final String conversationId;

  /// Creates a [SendMessageEvent] with the given [content] and [conversationId].
  const SendMessageEvent({
    required this.content,
    required this.conversationId,
  });

  @override
  List<Object?> get props => [content, conversationId];
}

/// Event to load all messages for a specific conversation.
///
/// Typically dispatched when a chat screen is first opened
/// to populate the message history.
class LoadMessagesEvent extends ChatEvent {
  /// The ID of the conversation whose messages should be loaded.
  final String conversationId;

  /// Creates a [LoadMessagesEvent] for the given [conversationId].
  const LoadMessagesEvent({required this.conversationId});

  @override
  List<Object?> get props => [conversationId];
}

/// Event to reset the chat state back to initial.
///
/// Used when navigating away from a chat screen or when the
/// conversation context needs to be cleared.
class ClearChatEvent extends ChatEvent {
  /// Creates a [ClearChatEvent].
  const ClearChatEvent();
}
