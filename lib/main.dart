import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'data/datasources/local/database_helper.dart';
import 'data/datasources/local/conversation_local_datasource.dart';
import 'data/datasources/local/message_local_datasource.dart';
import 'data/datasources/local/settings_local_datasource.dart';
import 'data/datasources/remote/ai_remote_datasource.dart';
import 'data/repositories/conversation_repository_impl.dart';
import 'data/repositories/message_repository_impl.dart';
import 'data/repositories/settings_repository_impl.dart';
import 'data/repositories/ai_repository_impl.dart';
import 'domain/usecases/add_message.dart';
import 'domain/usecases/create_conversation.dart';
import 'domain/usecases/delete_conversation.dart';
import 'domain/usecases/get_conversations.dart';
import 'domain/usecases/get_messages.dart';
import 'domain/usecases/get_settings.dart';
import 'domain/usecases/save_settings.dart';
import 'domain/usecases/get_dark_mode.dart';
import 'domain/usecases/save_dark_mode.dart';
import 'domain/usecases/send_ai_message.dart';
import 'domain/usecases/update_conversation.dart';
import 'domain/usecases/get_conversation_by_id.dart';
import 'presentation/blocs/chat/chat_bloc.dart';
import 'presentation/blocs/conversation/conversation_bloc.dart';
import 'presentation/blocs/settings/settings_bloc.dart';
import 'presentation/blocs/settings/settings_event.dart';
import 'presentation/blocs/settings/settings_state.dart';
import 'presentation/screens/conversations_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Local Database
  final databaseHelper = DatabaseHelper.instance;
  await databaseHelper.database; // Ensure database is created/opened

  // Data Sources
  final conversationLocalDataSource = ConversationLocalDataSource(databaseHelper);
  final messageLocalDataSource = MessageLocalDataSource(databaseHelper);
  final settingsLocalDataSource = SettingsLocalDataSource(databaseHelper);
  final aiRemoteDataSource = AiRemoteDataSource();

  // Repositories
  final conversationRepository = ConversationRepositoryImpl(conversationLocalDataSource);
  final messageRepository = MessageRepositoryImpl(messageLocalDataSource);
  final settingsRepository = SettingsRepositoryImpl(settingsLocalDataSource);
  final aiRepository = AiRepositoryImpl(aiRemoteDataSource);

  // Use Cases
  final getConversations = GetConversations(conversationRepository);
  final createConversation = CreateConversation(conversationRepository);
  final deleteConversation = DeleteConversation(conversationRepository, messageRepository);
  final updateConversation = UpdateConversation(conversationRepository);
  final getConversationById = GetConversationById(conversationRepository);

  final getMessages = GetMessages(messageRepository);
  final addMessage = AddMessage(messageRepository);
  final sendAiMessage = SendAiMessage(aiRepository);

  final getSettings = GetSettings(settingsRepository);
  final saveSettings = SaveSettings(settingsRepository);
  final getDarkMode = GetDarkMode(settingsRepository);
  final saveDarkMode = SaveDarkMode(settingsRepository);

  runApp(MyApp(
    getConversations: getConversations,
    createConversation: createConversation,
    deleteConversation: deleteConversation,
    updateConversation: updateConversation,
    getConversationById: getConversationById,
    getMessages: getMessages,
    addMessage: addMessage,
    sendAiMessage: sendAiMessage,
    getSettings: getSettings,
    saveSettings: saveSettings,
    getDarkMode: getDarkMode,
    saveDarkMode: saveDarkMode,
  ));
}

class MyApp extends StatelessWidget {
  final GetConversations getConversations;
  final CreateConversation createConversation;
  final DeleteConversation deleteConversation;
  final UpdateConversation updateConversation;
  final GetConversationById getConversationById;
  final GetMessages getMessages;
  final AddMessage addMessage;
  final SendAiMessage sendAiMessage;
  final GetSettings getSettings;
  final SaveSettings saveSettings;
  final GetDarkMode getDarkMode;
  final SaveDarkMode saveDarkMode;

  const MyApp({
    super.key,
    required this.getConversations,
    required this.createConversation,
    required this.deleteConversation,
    required this.updateConversation,
    required this.getConversationById,
    required this.getMessages,
    required this.addMessage,
    required this.sendAiMessage,
    required this.getSettings,
    required this.saveSettings,
    required this.getDarkMode,
    required this.saveDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ConversationBloc>(
          create: (_) => ConversationBloc(
            getConversations: getConversations,
            createConversation: createConversation,
            deleteConversation: deleteConversation,
          ),
        ),
        BlocProvider<SettingsBloc>(
          create: (_) => SettingsBloc(
            getSettings: getSettings,
            saveSettings: saveSettings,
            getDarkMode: getDarkMode,
            saveDarkMode: saveDarkMode,
          )..add(LoadSettingsEvent()), // Load settings immediately to apply theme
        ),
        BlocProvider<ChatBloc>(
          create: (_) => ChatBloc(
            getMessages: getMessages,
            addMessage: addMessage,
            sendAiMessage: sendAiMessage,
            getSettings: getSettings,
            updateConversation: updateConversation,
            getConversationById: getConversationById,
          ),
        ),
      ],
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          bool isDarkMode = false;
          if (state is SettingsLoaded) {
            isDarkMode = state.isDarkMode;
          } else if (state is SettingsSaved) {
            isDarkMode = state.isDarkMode;
          }

          return MaterialApp(
            title: 'AI Chat Assistant',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: const ConversationsScreen(),
          );
        },
      ),
    );
  }
}
