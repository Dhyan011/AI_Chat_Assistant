import 'package:equatable/equatable.dart';
import 'package:ai_chat_assistant/domain/entities/conversation.dart';

/// Base class for all conversation-related states.
///
/// Extends [Equatable] for value-based equality, enabling the BLoC
/// to avoid unnecessary widget rebuilds when state hasn't changed.
abstract class ConversationState extends Equatable {
  /// Creates a [ConversationState].
  const ConversationState();

  @override
  List<Object?> get props => [];
}

/// The initial state before conversations have been loaded.
///
/// Emitted when the conversation BLoC is first created.
class ConversationInitial extends ConversationState {
  /// Creates a [ConversationInitial] state.
  const ConversationInitial();
}

/// Indicates that conversations are being loaded from storage.
///
/// The UI should show a loading indicator while in this state.
class ConversationLoading extends ConversationState {
  /// Creates a [ConversationLoading] state.
  const ConversationLoading();
}

/// Conversations have been successfully loaded.
///
/// Contains a non-empty list of [conversations] sorted by most recently
/// updated. The UI should render each conversation as a list item.
class ConversationLoaded extends ConversationState {
  /// The list of loaded conversations.
  final List<Conversation> conversations;

  /// Creates a [ConversationLoaded] state with the given [conversations].
  const ConversationLoaded({required this.conversations});

  @override
  List<Object?> get props => [conversations];
}

/// No conversations exist yet.
///
/// Emitted when the storage returns an empty list. The UI should
/// display an empty-state illustration with a CTA to start a new chat.
class ConversationEmpty extends ConversationState {
  /// Creates a [ConversationEmpty] state.
  const ConversationEmpty();
}

/// An error occurred while loading or mutating conversations.
///
/// Carries a human-readable [message] for display in the UI.
class ConversationError extends ConversationState {
  /// A human-readable error description.
  final String message;

  /// Creates a [ConversationError] state with the given [message].
  const ConversationError({required this.message});

  @override
  List<Object?> get props => [message];
}
