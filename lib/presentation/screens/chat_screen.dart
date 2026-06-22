import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ai_chat_assistant/domain/entities/conversation.dart';
import 'package:ai_chat_assistant/presentation/blocs/chat/chat_bloc.dart';
import 'package:ai_chat_assistant/presentation/blocs/chat/chat_event.dart';
import 'package:ai_chat_assistant/presentation/blocs/chat/chat_state.dart';
import 'package:ai_chat_assistant/presentation/blocs/conversation/conversation_bloc.dart';
import 'package:ai_chat_assistant/presentation/blocs/conversation/conversation_event.dart';
import 'package:ai_chat_assistant/presentation/widgets/message_bubble.dart';
import 'package:ai_chat_assistant/presentation/widgets/typing_indicator.dart';

/// The chat screen for a specific conversation.
///
/// Displays the full message history with a bottom composer for sending
/// new messages. Features auto-scroll to the latest message, a typing
/// indicator during AI processing, and proper error handling via
/// SnackBars. The send button and text field are disabled while
/// awaiting an AI response.
class ChatScreen extends StatefulWidget {
  /// The conversation this chat screen is displaying.
  final Conversation conversation;

  /// Creates a [ChatScreen] for the given [conversation].
  const ChatScreen({super.key, required this.conversation});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<ChatBloc>().add(
          LoadMessagesEvent(conversationId: widget.conversation.id),
        );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.conversation.title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(
              Icons.delete_outline_rounded,
              color: colorScheme.error,
            ),
            tooltip: 'Delete conversation',
            onPressed: () => _confirmDelete(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // Message list.
          Expanded(
            child: BlocConsumer<ChatBloc, ChatState>(
              listener: (context, state) {
                if (state is ChatError) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              color: colorScheme.onError,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Text(state.message)),
                          ],
                        ),
                        backgroundColor: colorScheme.error,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        margin: const EdgeInsets.all(16),
                        duration: const Duration(seconds: 5),
                        action: SnackBarAction(
                          label: 'Dismiss',
                          textColor: colorScheme.onError,
                          onPressed: () {
                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          },
                        ),
                      ),
                    );
                }
              },
              builder: (context, state) {
                final messages = _messagesFromState(state);
                final isLoading = state is ChatLoading;

                if (state is ChatInitial) {
                  return const SizedBox.shrink();
                }

                if (messages.isEmpty && !isLoading) {
                  return _buildEmptyChatState(theme, colorScheme);
                }

                // Determine total item count: messages + optional typing indicator.
                final itemCount = messages.length + (isLoading ? 1 : 0);

                return ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  padding: const EdgeInsets.only(top: 16, bottom: 8),
                  itemCount: itemCount,
                  itemBuilder: (context, index) {
                    // When reversed, index 0 is the bottom.
                    // Show typing indicator at index 0 if loading.
                    if (isLoading && index == 0) {
                      return const TypingIndicator();
                    }

                    // Offset index for typing indicator.
                    final messageIndex = isLoading ? index - 1 : index;
                    final reversedIndex =
                        messages.length - 1 - messageIndex;

                    if (reversedIndex < 0 || reversedIndex >= messages.length) {
                      return const SizedBox.shrink();
                    }

                    return MessageBubble(message: messages[reversedIndex]);
                  },
                );
              },
            ),
          ),

          // Divider line.
          Divider(
            height: 1,
            thickness: 0.5,
            color: colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),

          // Bottom message composer.
          _buildComposer(theme, colorScheme),
        ],
      ),
    );
  }

  /// Builds the empty chat state when no messages exist yet.
  Widget _buildEmptyChatState(ThemeData theme, ColorScheme colorScheme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.chat_bubble_outline_rounded,
                size: 36,
                color: colorScheme.primary.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Start the Conversation',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Type a message below to begin chatting',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.45),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the bottom message composer with text field and send button.
  Widget _buildComposer(ThemeData theme, ColorScheme colorScheme) {
    return BlocBuilder<ChatBloc, ChatState>(
      builder: (context, state) {
        final isLoading = state is ChatLoading;

        return SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Message text field.
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: TextField(
                      controller: _messageController,
                      focusNode: _focusNode,
                      enabled: !isLoading,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.newline,
                      decoration: InputDecoration(
                        hintText: isLoading
                            ? 'Waiting for response...'
                            : 'Type a message...',
                        hintStyle: TextStyle(
                          color:
                              colorScheme.onSurface.withValues(alpha: 0.4),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        border: InputBorder.none,
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Send button.
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  child: Material(
                    color: isLoading
                        ? colorScheme.primary.withValues(alpha: 0.4)
                        : colorScheme.primary,
                    borderRadius: BorderRadius.circular(22),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: isLoading ? null : _sendMessage,
                      child: Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.send_rounded,
                          color: colorScheme.onPrimary,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Sends the current message if it's non-empty.
  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    context.read<ChatBloc>().add(
          SendMessageEvent(
            content: text,
            conversationId: widget.conversation.id,
          ),
        );
    _messageController.clear();
    _focusNode.requestFocus();
  }

  /// Shows a confirmation dialog before deleting the conversation.
  void _confirmDelete(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Delete Conversation'),
          content: Text(
            'Are you sure you want to delete "${widget.conversation.title}"?\n\nAll messages will be permanently removed.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: TextStyle(color: colorScheme.onSurface),
              ),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                context.read<ConversationBloc>().add(
                      DeleteConversationEvent(id: widget.conversation.id),
                    );
                Navigator.pop(context);
              },
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.error,
                foregroundColor: colorScheme.onError,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  /// Extracts the message list from any chat state.
  List<dynamic> _messagesFromState(ChatState state) {
    if (state is ChatLoaded) return state.messages;
    if (state is ChatLoading) return state.messages;
    if (state is ChatError) return state.messages;
    return [];
  }
}
