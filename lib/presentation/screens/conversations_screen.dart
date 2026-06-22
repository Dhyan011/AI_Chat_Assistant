import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ai_chat_assistant/domain/entities/conversation.dart';
import 'package:ai_chat_assistant/presentation/blocs/conversation/conversation_bloc.dart';
import 'package:ai_chat_assistant/presentation/blocs/conversation/conversation_event.dart';
import 'package:ai_chat_assistant/presentation/blocs/conversation/conversation_state.dart';
import 'package:ai_chat_assistant/presentation/widgets/conversation_card.dart';
import 'package:ai_chat_assistant/presentation/widgets/empty_state_widget.dart';
import 'package:ai_chat_assistant/presentation/screens/chat_screen.dart';
import 'package:ai_chat_assistant/presentation/screens/settings_screen.dart';

/// The main screen displaying all conversations.
///
/// Shows a list of existing conversations with swipe-to-delete support,
/// a floating action button to create new conversations, and navigation
/// to the settings and chat screens. Dispatches [LoadConversationsEvent]
/// on initialization to populate the list.
class ConversationsScreen extends StatefulWidget {
  /// Creates a [ConversationsScreen].
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ConversationBloc>().add(const LoadConversationsEvent());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Chat Assistant'),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showNewChatDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Chat'),
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      body: BlocBuilder<ConversationBloc, ConversationState>(
        builder: (context, state) {
          if (state is ConversationLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is ConversationEmpty) {
            return EmptyStateWidget(
              onPressed: () => _showNewChatDialog(context),
            );
          }

          if (state is ConversationLoaded) {
            return _buildConversationList(
              context,
              state.conversations,
              colorScheme,
            );
          }

          if (state is ConversationError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: colorScheme.error.withValues(alpha: 0.6),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton.icon(
                      onPressed: () {
                        context
                            .read<ConversationBloc>()
                            .add(const LoadConversationsEvent());
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          // ConversationInitial or any other state.
          return const SizedBox.shrink();
        },
      ),
    );
  }

  /// Builds the scrollable list of conversation cards.
  Widget _buildConversationList(
    BuildContext context,
    List<Conversation> conversations,
    ColorScheme colorScheme,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 88),
      itemCount: conversations.length,
      itemBuilder: (context, index) {
        final conversation = conversations[index];
        return ConversationCard(
          conversation: conversation,
          onTap: () => _navigateToChat(context, conversation),
          onDelete: () => _confirmDelete(context, conversation),
        );
      },
    );
  }

  /// Navigates to the chat screen for the given conversation.
  ///
  /// When returning, reloads the conversation list to reflect any
  /// changes made during the chat (e.g., updated timestamps).
  void _navigateToChat(BuildContext context, Conversation conversation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(conversation: conversation),
      ),
    ).then((_) {
      if (mounted) {
        context.read<ConversationBloc>().add(const LoadConversationsEvent());
      }
    });
  }

  /// Shows a confirmation dialog before deleting a conversation.
  void _confirmDelete(BuildContext context, Conversation conversation) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final colorScheme = theme.colorScheme;

        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Delete Conversation'),
          content: Text(
            'Are you sure you want to delete "${conversation.title}"?\n\nAll messages will be permanently removed.',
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
                      DeleteConversationEvent(id: conversation.id),
                    );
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

  /// Shows a dialog to create a new conversation with a title.
  void _showNewChatDialog(BuildContext context) {
    final titleController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);

        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('New Conversation'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Enter conversation title',
                prefixIcon: const Icon(Icons.chat_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a title';
                }
                return null;
              },
              onFieldSubmitted: (_) {
                if (formKey.currentState?.validate() ?? false) {
                  _createAndNavigate(
                    context,
                    dialogContext,
                    titleController.text.trim(),
                  );
                }
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  _createAndNavigate(
                    context,
                    dialogContext,
                    titleController.text.trim(),
                  );
                }
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  /// Creates a new conversation, closes the dialog, and navigates to chat.
  void _createAndNavigate(
    BuildContext parentContext,
    BuildContext dialogContext,
    String title,
  ) {
    Navigator.pop(dialogContext);

    final bloc = parentContext.read<ConversationBloc>();
    bloc.add(CreateConversationEvent(title: title));

    // Listen for the state change to get the newly created conversation
    // and navigate to it.
    bloc.stream.firstWhere((state) => state is ConversationLoaded).then(
      (state) {
        if (!mounted) return;
        final loaded = state as ConversationLoaded;
        // Navigate to the most recently created conversation (first in list,
        // assuming sorted by most recent).
        if (loaded.conversations.isNotEmpty) {
          final newConversation = loaded.conversations.first;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChatScreen(conversation: newConversation),
            ),
          ).then((_) {
            if (mounted) {
              context
                  .read<ConversationBloc>()
                  .add(const LoadConversationsEvent());
            }
          });
        }
      },
    );
  }
}
