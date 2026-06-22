import 'package:ai_chat_assistant/core/errors/app_exceptions.dart';
import 'package:ai_chat_assistant/data/datasources/local/conversation_local_datasource.dart';
import 'package:ai_chat_assistant/data/models/conversation_model.dart';
import 'package:ai_chat_assistant/domain/entities/conversation.dart';
import 'package:ai_chat_assistant/domain/repositories/conversation_repository.dart';

/// Concrete implementation of [ConversationRepository] that delegates
/// persistence to [ConversationLocalDataSource].
///
/// Handles the translation between domain [Conversation] entities and
/// data [ConversationModel] objects, and ensures all errors are surfaced
/// as [AppException] subtypes.
class ConversationRepositoryImpl implements ConversationRepository {
  /// The local datasource used for conversation persistence.
  final ConversationLocalDataSource _localDataSource;

  /// Creates a [ConversationRepositoryImpl] with the given [localDataSource].
  ConversationRepositoryImpl({
    required ConversationLocalDataSource localDataSource,
  }) : _localDataSource = localDataSource;

  /// Returns all conversations as domain entities, ordered by most
  /// recently updated first.
  @override
  Future<List<Conversation>> getAllConversations() async {
    try {
      final models = await _localDataSource.getAllConversations();
      return models.map((model) => model.toEntity()).toList();
    } on AppException {
      rethrow;
    } catch (e) {
      throw LocalStorageException(
        'Failed to get conversations: ${e.toString()}',
      );
    }
  }

  /// Returns the conversation with the given [id], or `null` if not found.
  @override
  Future<Conversation?> getConversationById(String id) async {
    try {
      final model = await _localDataSource.getConversationById(id);
      return model?.toEntity();
    } on AppException {
      rethrow;
    } catch (e) {
      throw LocalStorageException(
        'Failed to get conversation: ${e.toString()}',
      );
    }
  }

  /// Inserts a new conversation into persistent storage.
  @override
  Future<void> insertConversation(Conversation conversation) async {
    try {
      final model = ConversationModel.fromEntity(conversation);
      await _localDataSource.insertConversation(model);
    } on AppException {
      rethrow;
    } catch (e) {
      throw LocalStorageException(
        'Failed to insert conversation: ${e.toString()}',
      );
    }
  }

  /// Deletes the conversation with the given [id] and its associated
  /// messages (via cascading foreign key).
  @override
  Future<void> deleteConversation(String id) async {
    try {
      await _localDataSource.deleteConversation(id);
    } on AppException {
      rethrow;
    } catch (e) {
      throw LocalStorageException(
        'Failed to delete conversation: ${e.toString()}',
      );
    }
  }

  /// Updates an existing conversation in persistent storage.
  @override
  Future<void> updateConversation(Conversation conversation) async {
    try {
      final model = ConversationModel.fromEntity(conversation);
      await _localDataSource.updateConversation(model);
    } on AppException {
      rethrow;
    } catch (e) {
      throw LocalStorageException(
        'Failed to update conversation: ${e.toString()}',
      );
    }
  }
}
