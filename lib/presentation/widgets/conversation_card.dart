import 'package:flutter/material.dart';

import 'package:ai_chat_assistant/domain/entities/conversation.dart';
import 'package:ai_chat_assistant/core/utils/date_formatter.dart';

/// A premium conversation list item card with swipe-to-delete support.
///
/// Displays the conversation title, relative timestamp, and a leading
/// avatar with a chat icon. Wrapped in a [Dismissible] widget for
/// swipe-to-delete with a red background and delete icon. Features
/// subtle elevation, rounded corners, and smooth animations.
class ConversationCard extends StatelessWidget {
  /// The conversation entity to display.
  final Conversation conversation;

  /// Callback invoked when the card is tapped.
  final VoidCallback onTap;

  /// Callback invoked when the card is swiped to delete.
  final VoidCallback onDelete;

  /// Creates a [ConversationCard] for the given [conversation].
  const ConversationCard({
    super.key,
    required this.conversation,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Dismissible(
        key: ValueKey(conversation.id),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => onDelete(),
        confirmDismiss: (_) async {
          // Let the parent handle confirmation.
          return true;
        },
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          decoration: BoxDecoration(
            color: colorScheme.error,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            Icons.delete_outline_rounded,
            color: colorScheme.onError,
            size: 24,
          ),
        ),
        child: Material(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          elevation: 1,
          shadowColor: Colors.black.withValues(alpha: 0.08),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  // Leading avatar.
                  CircleAvatar(
                    radius: 22,
                    backgroundColor:
                        colorScheme.primary.withValues(alpha: 0.1),
                    child: Icon(
                      Icons.chat_rounded,
                      size: 20,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Title and timestamp.
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          conversation.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormatter.formatRelative(conversation.updatedAt),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color:
                                colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Trailing chevron.
                  Icon(
                    Icons.chevron_right_rounded,
                    color: colorScheme.onSurface.withValues(alpha: 0.3),
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
