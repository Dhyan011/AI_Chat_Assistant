import 'package:sqflite/sqflite.dart';

import 'package:ai_chat_assistant/core/errors/app_exceptions.dart';
import 'package:ai_chat_assistant/data/datasources/local/database_helper.dart';
import 'package:ai_chat_assistant/data/models/conversation_model.dart';

/// Local datasource responsible for persisting and retrieving
/// [ConversationModel] records from the SQLite database.
class ConversationLocalDataSource {
  /// The database helper used to obtain a [Database] reference.
  final DatabaseHelper _databaseHelper;

  /// Creates a [ConversationLocalDataSource] with the given [databaseHelper].
  ConversationLocalDataSource({required DatabaseHelper databaseHelper})
      : _databaseHelper = databaseHelper;

  /// Returns all conversations ordered by most recently updated first.
  ///
  /// Throws [LocalStorageException] if the query fails.
  Future<List<ConversationModel>> getAllConversations() async {
    try {
      final db = await _databaseHelper.database;
      final results = await db.query(
        'conversations',
        orderBy: 'updated_at DESC',
      );
      return results.map(ConversationModel.fromJson).toList();
    } catch (e) {
      throw LocalStorageException(
        'Failed to load conversations: ${e.toString()}',
      );
    }
  }

  /// Returns the conversation with the given [id], or `null` if not found.
  ///
  /// Throws [LocalStorageException] if the query fails.
  Future<ConversationModel?> getConversationById(String id) async {
    try {
      final db = await _databaseHelper.database;
      final results = await db.query(
        'conversations',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (results.isEmpty) return null;
      return ConversationModel.fromJson(results.first);
    } catch (e) {
      throw LocalStorageException(
        'Failed to load conversation: ${e.toString()}',
      );
    }
  }

  /// Inserts a conversation into the database.
  ///
  /// Uses [ConflictAlgorithm.replace] so that re-inserting an existing
  /// conversation id will update the row instead of throwing.
  ///
  /// Throws [LocalStorageException] if the insert fails.
  Future<void> insertConversation(ConversationModel model) async {
    try {
      final db = await _databaseHelper.database;
      await db.insert(
        'conversations',
        model.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw LocalStorageException(
        'Failed to insert conversation: ${e.toString()}',
      );
    }
  }

  /// Deletes the conversation with the given [id].
  ///
  /// Associated messages are automatically removed via the foreign key
  /// `ON DELETE CASCADE` constraint.
  ///
  /// Throws [LocalStorageException] if the delete fails.
  Future<void> deleteConversation(String id) async {
    try {
      final db = await _databaseHelper.database;
      await db.delete(
        'conversations',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw LocalStorageException(
        'Failed to delete conversation: ${e.toString()}',
      );
    }
  }

  /// Updates an existing conversation in the database.
  ///
  /// Throws [LocalStorageException] if the update fails.
  Future<void> updateConversation(ConversationModel model) async {
    try {
      final db = await _databaseHelper.database;
      await db.update(
        'conversations',
        model.toJson(),
        where: 'id = ?',
        whereArgs: [model.id],
      );
    } catch (e) {
      throw LocalStorageException(
        'Failed to update conversation: ${e.toString()}',
      );
    }
  }
}
