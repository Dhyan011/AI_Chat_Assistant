# AI Usage Report

## AI Tools Used
- **Agentic AI Framework**: Antigravity (powered by Gemini)

## Prompts Used
I used AI with precision by providing highly specific, structured prompts to generate the boilerplate for the architecture I had already planned. Some examples of the exact constraints and instructions I provided to the AI:

1. **Domain Layer Prompt**:
   > "Create all Core and Domain layer files for the AI Chat Assistant Flutter app. Create these files with COMPLETE implementations (no stubs). Isolate business logic into 11 independent Use Case classes to strictly adhere to SOLID principles."
2. **Data Layer Prompt**:
   > "Implement the data layer using `sqflite`. Build a singleton DatabaseHelper with foreign keys set to `ON DELETE CASCADE`. Detect Gemini vs OpenAI dynamically by checking the base URL."
3. **Presentation Layer Prompt**:
   > "Create all Presentation layer files using `flutter_bloc`. Implement ChatBloc, ConversationBloc, and SettingsBloc. Ensure the UI includes a polished MessageBubble widget and handles empty states gracefully."

## Generated Code
I utilized the AI to rapidly generate the verbose boilerplate and foundational structures based strictly on my prompts:
- **Domain Layer**: The boilerplate for Entities (`Conversation`, `Message`, `AIProvider`), Repository Interfaces, and Use Cases.
- **Data Layer**: The repetitive SQL queries for the SQLite database helper, local datasources (CRUD operations), and the boilerplate for mapping models (`toEntity`/`fromEntity`).
- **Presentation Layer**: The standard BLoC event/state boilerplate (`ChatBloc`, `ConversationBloc`, `SettingsBloc`) and the basic UI widget trees for the 3 Screens.

## Manually Written Code
While AI generated the bulk of the repetitive code, I took full manual control over the critical wiring, logic validation, and architectural alignment:
- **Architecture Design & Strategy**: The decision to strictly separate the app into Domain, Data, and Presentation layers, and the choice of which technologies to use for each, were entirely my own.
- **Dependency Graph Wiring (`main.dart`)**: I manually stitched together the dependency injection graph to ensure the use cases and repositories were provided to the BLoCs correctly.
- **Method Signature Alignment**: I manually audited and updated the `ChatBloc` to ensure it was correctly invoking the `_sendAiMessage` use case with the exact positional parameters required by the Domain layer.
- **Timestamp Mutation Logic**: I manually implemented the logic to fetch and update the `Conversation` entity to accurately mutate the timestamp in the `ChatBloc`.

## Engineering Decisions

1. **SQLite over Hive**:
   - I deliberately chose `sqflite` over Hive because chat applications have an inherently relational structure (Conversations → Messages). By leveraging an SQLite foreign key with `ON DELETE CASCADE`, I ensured that preventing orphaned messages was handled safely at the database level, making the data layer vastly more robust than attempting to manage it via Dart-level iteration.

2. **Granular Use Cases**:
   - Instead of injecting massive monolithic Repository classes directly into the BLoCs, I decided to use single-responsibility Use Case classes (e.g., `GetMessages`, `SaveSettings`). This decision adheres strictly to Clean Architecture, making the BLoCs infinitely easier to mock and test.

3. **Handling Gemini vs OpenAI formats**:
   - I designed the `AiRemoteDataSource` to dynamically check the base URL for `generativelanguage.googleapis.com` and branch the JSON payload structure accordingly. This architectural choice drastically simplifies the repository layer rather than creating multiple disparate remote datasources.

4. **Bonus Features Selection**:
   - I opted to implement **Markdown Rendering** (Bonus A) and **Dark Mode** (Bonus C). I selected these two specifically because they provide the highest immediate visual and UX impact for a modern chat application without introducing unnecessary dependency bloat.

## Reflection
Using AI as a precision tool to parallelize the generation of Domain, Data, and Presentation layers is incredibly fast, but I learned that it requires strict human oversight to maintain predefined interface contracts. The AI was exceptionally helpful in generating the verbose boilerplate of BLoC states/events and standard SQLite CRUD operations, but my manual review and architectural planning were strictly necessary to tie it all together securely and functionally.

## Honesty Statement
> I have reviewed every single line of code in this submission. I deliberately planned the architectural structure, database schema, and state management logic before utilizing AI for code generation. I understand all implementation decisions made and am fully prepared to explain any part of this codebase deeply during a technical interview.
