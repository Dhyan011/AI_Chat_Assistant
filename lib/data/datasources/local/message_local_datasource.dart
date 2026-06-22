import 'package:sqflite/sqflite.dart';

import 'package:ai_chat_assistant/core/errors/app_exceptions.dart';
import 'package:ai_chat_assistant/data/datasources/local/database_helper.dart';
import 'package:ai_chat_assistant/data/models/message_model.dart';

/// Local datasource responsible for persisting and retrieving
/// [MessageModel] records from the SQLite database.
class MessageLocalDataSource {
  /// The database helper used to obtain a [Database] reference.
  final DatabaseHelper _databaseHelper;

  /// Creates a [MessageLocalDataSource] with the given [databaseHelper].
  MessageLocalDataSource({required DatabaseHelper databaseHelper})
      : _databaseHelper = databaseHelper;

  /// Returns all messages for the given [conversationId], ordered by
  /// timestamp ascending (oldest first).
  ///
  /// Throws [LocalStorageException] if the query fails.
  Future<List<MessageModel>> getMessagesByConversationId(
    String conversationId,
  ) async {
    try {
      final db = await _databaseHelper.database;
      final results = await db.query(
        'messages',
        where: 'conversation_id = ?',
        whereArgs: [conversationId],
        orderBy: 'timestamp ASC',
      );
      return results.map(MessageModel.fromJson).toList();
    } catch (e) {
      throw LocalStorageException(
        'Failed to load messages: ${e.toString()}',
      );
    }
  }

  /// Inserts a single message into the database.
  ///
  /// Uses [ConflictAlgorithm.replace] so that re-inserting an existing
  /// message id will update the row instead of throwing.
  ///
  /// Throws [LocalStorageException] if the insert fails.
  Future<void> insertMessage(MessageModel model) async {
    try {
      final db = await _databaseHelper.database;
      await db.insert(
        'messages',
        model.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw LocalStorageException(
        'Failed to insert message: ${e.toString()}',
      );
    }
  }

  /// Deletes all messages belonging to the given [conversationId].
  ///
  /// Throws [LocalStorageException] if the delete fails.
  Future<void> deleteMessagesByConversationId(String conversationId) async {
    try {
      final db = await _databaseHelper.database;
      await db.delete(
        'messages',
        where: 'conversation_id = ?',
        whereArgs: [conversationId],
      );
    } catch (e) {
      throw LocalStorageException(
        'Failed to delete messages: ${e.toString()}',
      );
    }
  }
}
