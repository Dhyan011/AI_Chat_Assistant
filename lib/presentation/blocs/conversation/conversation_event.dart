import 'package:equatable/equatable.dart';

/// Base class for all conversation-related events.
///
/// Extends [Equatable] to enable value-based equality comparisons,
/// ensuring the BLoC can accurately detect duplicate events.
abstract class ConversationEvent extends Equatable {
  /// Creates a [ConversationEvent].
  const ConversationEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load all conversations from persistent storage.
///
/// Typically dispatched when the conversations screen is first opened
/// or after a conversation is created or deleted.
class LoadConversationsEvent extends ConversationEvent {
  /// Creates a [LoadConversationsEvent].
  const LoadConversationsEvent();
}

/// Event to create a new conversation with the given [title].
///
/// Triggers creation of a new [Conversation] entity with a generated UUID,
/// the provided title, and current timestamps.
class CreateConversationEvent extends ConversationEvent {
  /// The display title for the new conversation.
  final String title;

  /// Creates a [CreateConversationEvent] with the given [title].
  const CreateConversationEvent({required this.title});

  @override
  List<Object?> get props => [title];
}

/// Event to delete a conversation by its [id].
///
/// The associated use case is expected to cascade-delete all messages
/// belonging to the conversation.
class DeleteConversationEvent extends ConversationEvent {
  /// The unique identifier of the conversation to delete.
  final String id;

  /// Creates a [DeleteConversationEvent] for the conversation with the given [id].
  const DeleteConversationEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

/// Event to open a specific conversation by its [id].
///
/// Used for navigation tracking; the BLoC may emit a state that
/// signals the UI to navigate to the chat screen.
class OpenConversationEvent extends ConversationEvent {
  /// The unique identifier of the conversation to open.
  final String id;

  /// Creates an [OpenConversationEvent] for the conversation with the given [id].
  const OpenConversationEvent({required this.id});

  @override
  List<Object?> get props => [id];
}
