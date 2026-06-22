import 'package:flutter/material.dart';

/// A visually appealing empty state widget for when no conversations exist.
///
/// Displays a large chat icon, title text, descriptive subtitle, and a
/// call-to-action button. Uses theme colors and proper spacing for a
/// premium look that works in both light and dark modes.
class EmptyStateWidget extends StatelessWidget {
  /// Callback invoked when the "Start New Chat" button is pressed.
  final VoidCallback onPressed;

  /// Creates an [EmptyStateWidget] with the given [onPressed] callback.
  const EmptyStateWidget({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Large decorative icon with subtle background circle.
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.chat_bubble_outline_rounded,
                size: 56,
                color: colorScheme.primary.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 32),

            // Title text.
            Text(
              'No Conversations Yet',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),

            // Subtitle text.
            Text(
              'Start a new conversation to begin\nchatting with AI',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.55),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 36),

            // CTA button.
            FilledButton.icon(
              onPressed: onPressed,
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Start New Chat'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
