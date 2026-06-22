# AI Chat Assistant

A production-quality Flutter mobile application that allows users to interact with configurable AI providers (OpenAI, Gemini, OpenRouter, LM Studio) through a modern chat experience. The app features local persistence using SQLite, clean architecture, and robust state management via BLoC.

## Features
- **Configurable AI Providers**: Switch between OpenAI, Gemini, OpenRouter, or local models via LM Studio.
- **Local Persistence**: All conversations and messages survive app restarts using an SQLite database.
- **Clean Architecture**: Strong separation of concerns across Domain, Data, and Presentation layers.
- **Robust State Management**: Predictable UI updates and duplicate request prevention using `flutter_bloc`.
- **Markdown Rendering (Bonus A)**: Assistant messages support Markdown formatting (headers, bold, lists, code blocks).
- **Dark Mode (Bonus C)**: Premium dark and light themes with user preference saved to local storage.

## Setup Instructions

### Prerequisites
- Flutter SDK `^3.2.0`
- Dart SDK `^3.2.0`
- Android Studio / Xcode for deployment

### Getting Started
1. **Clone the repository** or copy the project folder.
2. **Install dependencies**:
   ```bash
   flutter pub get
   ```
3. **Run the app**:
   ```bash
   flutter run
   ```
   *(Note: No code generation via `build_runner` is required as this project uses `sqflite` rather than Hive.)*

## AI Provider Configuration

By default, the app requires an API key to communicate with an AI provider.
1. Open the app and tap the **Settings (gear)** icon in the AppBar.
2. Fill out the configuration form. You can use the Quick-Fill buttons to populate the Base URL for common providers.
   - **OpenAI**: `https://api.openai.com/v1`, Model: `gpt-4o-mini`
   - **Gemini**: `https://generativelanguage.googleapis.com/v1beta`, Model: `gemini-1.5-flash`
   - **OpenRouter**: `https://openrouter.ai/api/v1`, Model: `anthropic/claude-3-haiku`
   - **LM Studio**: `http://10.0.2.2:1234/v1` (for Android emulator), Model: `local-model`
3. Enter your **API Key**.
4. Tap **Save Settings**.

## Environment Variables

**Important Security Note**: In alignment with the project constraints ("Never commit or hardcode API keys"), this application does **not** use static `.env` files or hardcoded environment variables. 

Instead, the "Environment Variables" (Base URL, API Key, and Model name) are securely provided by the user **at runtime** via the Settings Screen. These values are persisted securely in the local SQLite database and are injected into the HTTP requests dynamically, satisfying the highest standards of mobile app security.

## Application Architecture

This project strictly adheres to **Clean Architecture** principles to separate business logic, data persistence, and UI rendering:

- **Domain Layer** (`lib/domain/`): Pure Dart code containing Entities, abstract Repository interfaces, and isolated Use Cases. Does not depend on Flutter or external packages (except Equatable).
- **Data Layer** (`lib/data/`): Contains Models (DTOs), local data sources (SQLite `DatabaseHelper`), remote data sources (HTTP API calls), and concrete Repository implementations.
- **Presentation Layer** (`lib/presentation/`): Contains all Flutter UI elements (Widgets, Screens) and State Management (BLoCs). Relies exclusively on Domain Use Cases.
- **Core Layer** (`lib/core/`): Shared utilities, theming, constants, and custom `AppException` definitions used across the app.

## Bloc Architecture Overview

The application utilizes three main BLoCs for state management:

1. **ConversationBloc**
   - **Events**: `LoadConversationsEvent`, `CreateConversationEvent`, `DeleteConversationEvent`
   - **States**: `ConversationLoading`, `ConversationLoaded`, `ConversationEmpty`, `ConversationError`
   - **Role**: Manages the list of chat threads on the home screen. Coordinates with the database to cascade deletions of messages when a conversation is deleted.

2. **ChatBloc**
   - **Events**: `LoadMessagesEvent`, `SendMessageEvent`, `ClearChatEvent`
   - **States**: `ChatInitial`, `ChatLoading`, `ChatLoaded`, `ChatError`
   - **Role**: Handles the full message send-receive cycle. Creates the user message, persists it, emits a loading state (which disables the send button), communicates with the AI API, persists the AI response, and updates the conversation timestamp.

3. **SettingsBloc**
   - **Events**: `LoadSettingsEvent`, `SaveSettingsEvent`, `LoadDarkModeEvent`, `ToggleDarkModeEvent`
   - **States**: `SettingsInitial`, `SettingsLoading`, `SettingsLoaded`, `SettingsSaved`, `SettingsError`
   - **Role**: Validates and persists AI Provider settings and the app theme (Dark Mode) preference. Provides the active settings down the widget tree.

## Local Storage Design

**Database Choice**: `sqflite` (SQLite)
SQLite was chosen over Hive for its robust relational data handling. A chat application inherently has a relational structure (Conversations → Messages). SQLite allows us to use Foreign Keys with `ON DELETE CASCADE`, ensuring that when a conversation is deleted, all its associated messages are automatically removed by the database engine, avoiding orphan records and simplifying application logic.

### Schema Overview:
- `conversations` table: `id`, `title`, `created_at`, `updated_at`
- `messages` table: `id`, `conversation_id` (FK), `role`, `content`, `timestamp`
- `ai_providers` table: `id`, `provider_name`, `base_url`, `model`, `api_key`
- `app_settings` table: Key-value store for preferences like active provider ID and dark mode status.

## Known Limitations
- The HTTP client timeout is fixed at 30 seconds. Extremely slow, large models (e.g., in LM Studio on older hardware) might hit this timeout.
- Streaming responses (Bonus D) were not implemented in this version; the user must wait for the full message to complete generation.
