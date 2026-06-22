import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import 'package:ai_chat_assistant/core/errors/app_exceptions.dart';
import 'package:ai_chat_assistant/domain/entities/message.dart';
import 'package:ai_chat_assistant/domain/usecases/get_messages.dart';
import 'package:ai_chat_assistant/domain/usecases/add_message.dart';
import 'package:ai_chat_assistant/domain/usecases/send_ai_message.dart';
import 'package:ai_chat_assistant/domain/usecases/get_settings.dart';
import 'package:ai_chat_assistant/domain/usecases/update_conversation.dart';
import 'package:ai_chat_assistant/domain/usecases/get_conversation_by_id.dart';

import 'chat_event.dart';
import 'chat_state.dart';

/// BLoC that manages the chat message lifecycle.
///
/// Coordinates loading messages from local storage, sending user messages
/// to the configured AI provider, persisting responses, and updating
/// conversation metadata. Handles the complete send-receive cycle:
///
/// 1. Persist user message → 2. Show typing indicator → 3. Call AI →
/// 4. Persist AI response → 5. Update conversation timestamp.
class ChatBloc extends Bloc<ChatEvent, ChatState> {
  /// Use case to retrieve messages for a conversation.
  final GetMessages _getMessages;

  /// Use case to persist a single message.
  final AddMessage _addMessage;

  /// Use case to send messages to the AI provider and receive a response.
  final SendAiMessage _sendAiMessage;

  /// Use case to retrieve the current AI provider settings.
  final GetSettings _getSettings;

  /// Use case to update conversation metadata (e.g., updatedAt timestamp).
  final UpdateConversation _updateConversation;

  /// Use case to retrieve a conversation by its ID.
  final GetConversationById _getConversationById;

  /// UUID generator for creating unique message identifiers.
  final Uuid _uuid = const Uuid();

  /// Creates a [ChatBloc] with the required use cases.
  ///
  /// All use cases are injected via constructor for testability.
  ChatBloc({
    required GetMessages getMessages,
    required AddMessage addMessage,
    required SendAiMessage sendAiMessage,
    required GetSettings getSettings,
    required UpdateConversation updateConversation,
    required GetConversationById getConversationById,
  })  : _getMessages = getMessages,
        _addMessage = addMessage,
        _sendAiMessage = sendAiMessage,
        _getSettings = getSettings,
        _updateConversation = updateConversation,
        _getConversationById = getConversationById,
        super(const ChatInitial()) {
    on<LoadMessagesEvent>(_onLoadMessages);
    on<SendMessageEvent>(_onSendMessage);
    on<ClearChatEvent>(_onClearChat);
  }

  /// Handles [LoadMessagesEvent] by fetching all messages for the conversation.
  Future<void> _onLoadMessages(
    LoadMessagesEvent event,
    Emitter<ChatState> emit,
  ) async {
    emit(const ChatLoading(messages: []));
    try {
      final messages = await _getMessages(event.conversationId);
      emit(ChatLoaded(messages: messages));
    } on AppException catch (e) {
      emit(ChatError(message: e.message));
    } catch (e) {
      emit(ChatError(message: 'Failed to load messages: ${e.toString()}'));
    }
  }

  /// Handles [SendMessageEvent] with the full send-receive cycle.
  ///
  /// Creates and persists the user message, sends the full conversation
  /// context to the AI, persists the response, and updates the
  /// conversation's updatedAt timestamp.
  Future<void> _onSendMessage(
    SendMessageEvent event,
    Emitter<ChatState> emit,
  ) async {
    final currentMessages = _currentMessages;
    final now = DateTime.now();

    // 1. Create user message entity.
    final userMessage = Message(
      id: _uuid.v4(),
      conversationId: event.conversationId,
      role: 'user',
      content: event.content,
      timestamp: now,
    );

    try {
      // 2. Persist the user message.
      await _addMessage(userMessage);

      final updatedMessages = [...currentMessages, userMessage];

      // 3. Emit loading state with the user message visible (disables send).
      emit(ChatLoading(messages: updatedMessages));

      // 4. Get the active AI provider configuration.
      final provider = await _getSettings();
      if (provider == null) {
        emit(ChatError(
          message:
              'No AI provider configured. Please set up a provider in Settings.',
          messages: updatedMessages,
        ));
        return;
      }

      // 5. Send all conversation messages to the AI provider.
      final aiResponseContent = await _sendAiMessage(
        updatedMessages,
        provider,
      );

      // 6. Create assistant message entity from the response.
      final assistantMessage = Message(
        id: _uuid.v4(),
        conversationId: event.conversationId,
        role: 'assistant',
        content: aiResponseContent,
        timestamp: DateTime.now(),
      );

      // 7. Persist the assistant message.
      await _addMessage(assistantMessage);

      // 8. Update conversation's updatedAt timestamp.
      final conversation = await _getConversationById(event.conversationId);
      if (conversation != null) {
        final updatedConversation = conversation.copyWith(updatedAt: DateTime.now());
        await _updateConversation(updatedConversation);
      }

      // 9. Emit loaded state with all messages including the AI response.
      final allMessages = [...updatedMessages, assistantMessage];
      emit(ChatLoaded(messages: allMessages));
    } on NetworkException catch (e) {
      emit(ChatError(
        message: e.message,
        messages: [...currentMessages, userMessage],
      ));
    } on AuthenticationException catch (e) {
      emit(ChatError(
        message: e.message,
        messages: [...currentMessages, userMessage],
      ));
    } on RateLimitException catch (e) {
      emit(ChatError(
        message: e.message,
        messages: [...currentMessages, userMessage],
      ));
    } on ServerTimeoutException catch (e) {
      emit(ChatError(
        message: e.message,
        messages: [...currentMessages, userMessage],
      ));
    } on InvalidResponseException catch (e) {
      emit(ChatError(
        message: e.message,
        messages: [...currentMessages, userMessage],
      ));
    } on AppException catch (e) {
      emit(ChatError(
        message: e.message,
        messages: [...currentMessages, userMessage],
      ));
    } catch (e) {
      emit(ChatError(
        message: 'An unexpected error occurred. Please try again.',
        messages: [...currentMessages, userMessage],
      ));
    }
  }

  /// Handles [ClearChatEvent] by resetting to the initial state.
  void _onClearChat(
    ClearChatEvent event,
    Emitter<ChatState> emit,
  ) {
    emit(const ChatInitial());
  }

  /// Extracts the current message list from the active state.
  ///
  /// Returns an empty list if the state doesn't carry messages.
  List<Message> get _currentMessages {
    final currentState = state;
    if (currentState is ChatLoaded) return currentState.messages;
    if (currentState is ChatLoading) return currentState.messages;
    if (currentState is ChatError) return currentState.messages;
    return [];
  }
}
