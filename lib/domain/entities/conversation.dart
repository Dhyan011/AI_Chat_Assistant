import 'package:equatable/equatable.dart';

/// Represents a single conversation (chat thread) in the application.
///
/// Each conversation has a unique [id], a user-visible [title], and
/// timestamps tracking when it was created and last updated.
class Conversation extends Equatable {
  /// Unique identifier for this conversation.
  final String id;

  /// User-visible title of the conversation.
  final String title;

  /// The date and time when this conversation was created.
  final DateTime createdAt;

  /// The date and time when this conversation was last updated.
  final DateTime updatedAt;

  /// Creates a [Conversation] with the given properties.
  const Conversation({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Returns a copy of this [Conversation] with the given fields replaced.
  Conversation copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Conversation(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [id, title, createdAt, updatedAt];
}
