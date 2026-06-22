import 'package:intl/intl.dart';

/// Utility class for formatting [DateTime] values into human-readable strings.
///
/// Provides relative timestamps (e.g. "5 minutes ago") for conversation lists
/// and concise clock formats (e.g. "14:30") for message bubbles.
class DateFormatter {
  const DateFormatter._();

  /// Returns a human-friendly relative description of [dateTime].
  ///
  /// Examples:
  /// - Less than 1 minute ago → `'Just now'`
  /// - 5 minutes ago → `'5 minutes ago'`
  /// - 2 hours ago → `'2 hours ago'`
  /// - Yesterday → `'Yesterday'`
  /// - Older → `'Jun 22, 2025'`
  static String formatRelative(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.isNegative) {
      // Future dates fall back to the absolute format.
      return DateFormat.yMMMd().format(dateTime);
    }

    if (difference.inSeconds < 60) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return minutes == 1 ? '1 minute ago' : '$minutes minutes ago';
    }

    if (difference.inHours < 24) {
      final hours = difference.inHours;
      return hours == 1 ? '1 hour ago' : '$hours hours ago';
    }

    // Check if it was yesterday by comparing calendar dates.
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final dateOnly = DateTime(dateTime.year, dateTime.month, dateTime.day);
    if (dateOnly == yesterday) {
      return 'Yesterday';
    }

    // Anything older gets a readable absolute date.
    return DateFormat.yMMMd().format(dateTime);
  }

  /// Returns the time portion of [dateTime] in 24-hour `HH:mm` format.
  ///
  /// Used for message timestamps inside chat bubbles.
  static String formatTimestamp(DateTime dateTime) {
    return DateFormat('HH:mm').format(dateTime);
  }
}
