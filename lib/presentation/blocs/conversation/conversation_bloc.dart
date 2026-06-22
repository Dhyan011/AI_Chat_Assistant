import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import 'package:ai_chat_assistant/core/errors/app_exceptions.dart';
import 'package:ai_chat_assistant/domain/entities/conversation.dart';
import 'package:ai_chat_assistant/domain/usecases/get_conversations.dart';
import 'package:ai_chat_assistant/domain/usecases/create_conversation.dart';
import 'package:ai_chat_assistant/domain/usecases/delete_conversation.dart';

import 'conversation_event.dart';
import 'conversation_state.dart';

/// BLoC that manages the conversation list lifecycle.
///
/// Handles loading, creating, and deleting conversations. The delete
/// operation cascades to remove all associated messages via the
/// [DeleteConversation] use case. After any mutation, the full
/// conversation list is reloaded to ensure consistency.
class ConversationBloc extends Bloc<ConversationEvent, ConversationState> {
  /// Use case to retrieve all conversations from storage.
  final GetConversations _getConversations;

  /// Use case to persist a new conversation.
  final CreateConversation _createConversation;

  /// Use case to delete a conversation and its associated messages.
  final DeleteConversation _deleteConversation;

  /// UUID generator for creating unique conversation identifiers.
  final Uuid _uuid = const Uuid();

  /// Creates a [ConversationBloc] with the required use cases.
  ///
  /// All use cases are injected via constructor for testability.
  ConversationBloc({
    required GetConversations getConversations,
    required CreateConversation createConversation,
    required DeleteConversation deleteConversation,
  })  : _getConversations = getConversations,
        _createConversation = createConversation,
        _deleteConversation = deleteConversation,
        super(const ConversationInitial()) {
    on<LoadConversationsEvent>(_onLoadConversations);
    on<CreateConversationEvent>(_onCreateConversation);
    on<DeleteConversationEvent>(_onDeleteConversation);
  }

  /// Handles [LoadConversationsEvent] by fetching all conversations.
  ///
  /// Emits [ConversationLoaded] if conversations exist,
  /// [ConversationEmpty] if none are found.
  Future<void> _onLoadConversations(
    LoadConversationsEvent event,
    Emitter<ConversationState> emit,
  ) async {
    emit(const ConversationLoading());
    try {
      final conversations = await _getConversations();
      if (conversations.isEmpty) {
        emit(const ConversationEmpty());
      } else {
        emit(ConversationLoaded(conversations: conversations));
      }
    } on AppException catch (e) {
      emit(ConversationError(message: e.message));
    } catch (e) {
      emit(ConversationError(
        message: 'Failed to load conversations: ${e.toString()}',
      ));
    }
  }

  /// Handles [CreateConversationEvent] by creating and persisting a new conversation.
  ///
  /// Generates a UUID, sets both createdAt and updatedAt to now, persists
  /// the conversation, and reloads the full list.
  Future<void> _onCreateConversation(
    CreateConversationEvent event,
    Emitter<ConversationState> emit,
  ) async {
    try {
      final now = DateTime.now();
      final conversation = Conversation(
        id: _uuid.v4(),
        title: event.title,
        createdAt: now,
        updatedAt: now,
      );

      await _createConversation(conversation);

      // Reload the full list to ensure consistency.
      final conversations = await _getConversations();
      if (conversations.isEmpty) {
        emit(const ConversationEmpty());
      } else {
        emit(ConversationLoaded(conversations: conversations));
      }
    } on AppException catch (e) {
      emit(ConversationError(message: e.message));
    } catch (e) {
      emit(ConversationError(
        message: 'Failed to create conversation: ${e.toString()}',
      ));
    }
  }

  /// Handles [DeleteConversationEvent] by removing a conversation and its messages.
  ///
  /// The [DeleteConversation] use case is expected to cascade-delete
  /// all messages belonging to the conversation. After deletion,
  /// the full list is reloaded.
  Future<void> _onDeleteConversation(
    DeleteConversationEvent event,
    Emitter<ConversationState> emit,
  ) async {
    try {
      await _deleteConversation(event.id);

      // Reload the full list to ensure consistency.
      final conversations = await _getConversations();
      if (conversations.isEmpty) {
        emit(const ConversationEmpty());
      } else {
        emit(ConversationLoaded(conversations: conversations));
      }
    } on AppException catch (e) {
      emit(ConversationError(message: e.message));
    } catch (e) {
      emit(ConversationError(
        message: 'Failed to delete conversation: ${e.toString()}',
      ));
    }
  }
}
