import 'package:equatable/equatable.dart';

/// Represents a single chat message within a conversation.
///
/// The [role] field indicates whether the message was sent by the `'user'`
/// or the `'assistant'`.
class Message extends Equatable {
  /// Unique identifier for this message.
  final String id;

  /// The ID of the [Conversation] this message belongs to.
  final String conversationId;

  /// The role of the message sender – either `'user'` or `'assistant'`.
  final String role;

  /// The textual content of the message.
  final String content;

  /// The date and time when this message was created.
  final DateTime timestamp;

  /// Creates a [Message] with the given properties.
  const Message({
    required this.id,
    required this.conversationId,
    required this.role,
    required this.content,
    required this.timestamp,
  });

  /// Returns a copy of this [Message] with the given fields replaced.
  Message copyWith({
    String? id,
    String? conversationId,
    String? role,
    String? content,
    DateTime? timestamp,
  }) {
    return Message(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      role: role ?? this.role,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  List<Object?> get props => [id, conversationId, role, content, timestamp];
}
