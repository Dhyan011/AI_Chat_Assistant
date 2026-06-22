import 'package:flutter/material.dart';

/// An animated typing indicator that shows three bouncing dots.
///
/// Mimics the "someone is typing…" indicator seen in modern chat apps.
/// Three small circles animate vertically with a staggered delay pattern,
/// creating a wave-like bounce effect. The widget is styled as a
/// left-aligned bubble matching the assistant message appearance.
///
/// This is a [StatefulWidget] that manages its own [AnimationController]
/// and properly disposes of it to prevent memory leaks.
class TypingIndicator extends StatefulWidget {
  /// Creates a [TypingIndicator].
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  /// Individual dot animations with staggered intervals.
  late final Animation<double> _dot1;
  late final Animation<double> _dot2;
  late final Animation<double> _dot3;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat();

    // Stagger each dot's bounce across the animation timeline.
    _dot1 = _createDotAnimation(0.0, 0.4);
    _dot2 = _createDotAnimation(0.15, 0.55);
    _dot3 = _createDotAnimation(0.3, 0.7);
  }

  /// Creates a bounce animation for a single dot within the given interval.
  Animation<double> _createDotAnimation(double begin, double end) {
    return TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0, end: -8)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: -8, end: 0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(CurvedAnimation(
      parent: _controller,
      curve: Interval(begin, end, curve: Curves.linear),
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Avatar matching assistant style.
          CircleAvatar(
            radius: 16,
            backgroundColor: colorScheme.secondary.withValues(alpha: 0.15),
            child: Icon(
              Icons.smart_toy_rounded,
              size: 18,
              color: colorScheme.secondary,
            ),
          ),
          const SizedBox(width: 8),
          // Bubble containing the bouncing dots.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(18),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildDot(_dot1, colorScheme),
                    const SizedBox(width: 4),
                    _buildDot(_dot2, colorScheme),
                    const SizedBox(width: 4),
                    _buildDot(_dot3, colorScheme),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a single animated dot with vertical translation.
  Widget _buildDot(Animation<double> animation, ColorScheme colorScheme) {
    return Transform.translate(
      offset: Offset(0, animation.value),
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: colorScheme.onSurface.withValues(alpha: 0.4),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
