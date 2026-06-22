import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import 'package:ai_chat_assistant/domain/entities/message.dart';
import 'package:ai_chat_assistant/core/utils/date_formatter.dart';

/// A polished chat bubble widget that renders a single [Message].
///
/// User messages are right-aligned with a primary-colored bubble and
/// white text. Assistant messages are left-aligned with a surface-colored
/// bubble and use [MarkdownBody] for rich content rendering (code blocks,
/// bold, lists, etc.). Each bubble includes an avatar icon and a
/// timestamp below the bubble. Features a smooth fade-in animation on
/// first build.
class MessageBubble extends StatefulWidget {
  /// The message entity to render.
  final Message message;

  /// Creates a [MessageBubble] for the given [message].
  const MessageBubble({super.key, required this.message});

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 350),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  bool get _isUser => widget.message.role == 'user';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          mainAxisAlignment:
              _isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!_isUser) _buildAvatar(colorScheme),
            if (!_isUser) const SizedBox(width: 8),
            Flexible(child: _buildBubble(theme, colorScheme)),
            if (_isUser) const SizedBox(width: 8),
            if (_isUser) _buildAvatar(colorScheme),
          ],
        ),
      ),
    );
  }

  /// Builds the circular avatar with an appropriate icon.
  Widget _buildAvatar(ColorScheme colorScheme) {
    return CircleAvatar(
      radius: 16,
      backgroundColor: _isUser
          ? colorScheme.primary.withValues(alpha: 0.15)
          : colorScheme.secondary.withValues(alpha: 0.15),
      child: Icon(
        _isUser ? Icons.person_rounded : Icons.smart_toy_rounded,
        size: 18,
        color: _isUser ? colorScheme.primary : colorScheme.secondary,
      ),
    );
  }

  /// Builds the message bubble with content and timestamp.
  Widget _buildBubble(ThemeData theme, ColorScheme colorScheme) {
    final bubbleColor = _isUser
        ? colorScheme.primary
        : colorScheme.surfaceContainerHighest;
    final textColor = _isUser
        ? colorScheme.onPrimary
        : colorScheme.onSurface;

    return Column(
      crossAxisAlignment:
          _isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.72,
          ),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(_isUser ? 18 : 4),
              bottomRight: Radius.circular(_isUser ? 4 : 18),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: _isUser
              ? Text(
                  widget.message.content,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: textColor,
                    height: 1.4,
                  ),
                )
              : MarkdownBody(
                  data: widget.message.content,
                  selectable: true,
                  styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
                    p: theme.textTheme.bodyMedium?.copyWith(
                      color: textColor,
                      height: 1.4,
                    ),
                    code: theme.textTheme.bodySmall?.copyWith(
                      color: textColor,
                      backgroundColor:
                          colorScheme.onSurface.withValues(alpha: 0.08),
                      fontFamily: 'monospace',
                    ),
                    codeblockDecoration: BoxDecoration(
                      color: colorScheme.onSurface.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    h1: theme.textTheme.titleLarge?.copyWith(color: textColor),
                    h2: theme.textTheme.titleMedium?.copyWith(color: textColor),
                    h3: theme.textTheme.titleSmall?.copyWith(color: textColor),
                    listBullet: theme.textTheme.bodyMedium?.copyWith(
                      color: textColor,
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            DateFormatter.formatTimestamp(widget.message.timestamp),
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.45),
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }
}
