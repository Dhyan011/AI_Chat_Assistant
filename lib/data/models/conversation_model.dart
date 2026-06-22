import 'package:ai_chat_assistant/domain/entities/conversation.dart';

/// Data model for [Conversation] that handles serialization to and from
/// SQLite-compatible maps.
///
/// Timestamps are stored as milliseconds since epoch (INTEGER) in SQLite
/// for efficient ordering and range queries.
class ConversationModel {
  /// The unique identifier for the conversation.
  final String id;

  /// The display title of the conversation.
  final String title;

  /// When the conversation was first created.
  final DateTime createdAt;

  /// When the conversation was last modified (e.g. new message added).
  final DateTime updatedAt;

  /// Creates a [ConversationModel] with the given fields.
  const ConversationModel({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Converts this model to a SQLite-compatible map.
  ///
  /// Timestamps are serialized as [int] milliseconds since epoch.
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'created_at': createdAt.millisecondsSinceEpoch,
        'updated_at': updatedAt.millisecondsSinceEpoch,
      };

  /// Creates a [ConversationModel] from a SQLite row map.
  ///
  /// Expects `created_at` and `updated_at` to be [int] milliseconds
  /// since epoch.
  factory ConversationModel.fromJson(Map<String, dynamic> json) =>
      ConversationModel(
        id: json['id'] as String,
        title: json['title'] as String,
        createdAt:
            DateTime.fromMillisecondsSinceEpoch(json['created_at'] as int),
        updatedAt:
            DateTime.fromMillisecondsSinceEpoch(json['updated_at'] as int),
      );

  /// Converts this data model to a domain [Conversation] entity.
  Conversation toEntity() => Conversation(
        id: id,
        title: title,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  /// Creates a [ConversationModel] from a domain [Conversation] entity.
  factory ConversationModel.fromEntity(Conversation entity) =>
      ConversationModel(
        id: entity.id,
        title: entity.title,
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
      );
}
