import 'package:ai_chat_assistant/domain/entities/message.dart';

/// Data model for [Message] that handles serialization to and from
/// SQLite-compatible maps.
///
/// The [timestamp] is stored as milliseconds since epoch (INTEGER) in SQLite
/// for efficient ordering.
class MessageModel {
  /// The unique identifier for the message.
  final String id;

  /// The identifier of the conversation this message belongs to.
  final String conversationId;

  /// The role of the message author (e.g. 'user', 'assistant', 'system').
  final String role;

  /// The text content of the message.
  final String content;

  /// When the message was sent or received.
  final DateTime timestamp;

  /// Creates a [MessageModel] with the given fields.
  const MessageModel({
    required this.id,
    required this.conversationId,
    required this.role,
    required this.content,
    required this.timestamp,
  });

  /// Converts this model to a SQLite-compatible map.
  ///
  /// The [conversationId] is stored under the `conversation_id` column and
  /// [timestamp] is serialized as [int] milliseconds since epoch.
  Map<String, dynamic> toJson() => {
        'id': id,
        'conversation_id': conversationId,
        'role': role,
        'content': content,
        'timestamp': timestamp.millisecondsSinceEpoch,
      };

  /// Creates a [MessageModel] from a SQLite row map.
  ///
  /// Expects `conversation_id` as [String] and `timestamp` as [int]
  /// milliseconds since epoch.
  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
        id: json['id'] as String,
        conversationId: json['conversation_id'] as String,
        role: json['role'] as String,
        content: json['content'] as String,
        timestamp:
            DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
      );

  /// Converts this data model to a domain [Message] entity.
  Message toEntity() => Message(
        id: id,
        conversationId: conversationId,
        role: role,
        content: content,
        timestamp: timestamp,
      );

  /// Creates a [MessageModel] from a domain [Message] entity.
  factory MessageModel.fromEntity(Message entity) => MessageModel(
        id: entity.id,
        conversationId: entity.conversationId,
        role: entity.role,
        content: entity.content,
        timestamp: entity.timestamp,
      );
}
