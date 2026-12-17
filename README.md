# Vetifi Assistant – Veterinary Case Notes

A Flutter-based veterinary case notes assistant that simulates an AI-powered chat experience. It
allows users to enter veterinary case notes, receive streamed responses, and view extracted case
information in a structured format.

> **Disclaimer:** This project is a demonstration of a veterinary case-notes assistant. It does not
> provide veterinary diagnoses, medical advice, or treatment recommendations.

## Features

- **Streaming chat:** Simulates an AI response through incremental text chunks.
- **Mock AI service:** No API key or paid AI service required.
- **Failure simulation:** Simulates network failures and malformed or incomplete JSON responses.
- **Stop generation:** Cancels an ongoing response stream.
- **Retry:** Allows failed responses to be generated again.
- **Case details extraction:** Parses structured JSON containing:
    - Species
    - Age
    - Signs
    - Duration
    - Missing information
- **Graceful parsing:** Displays plain text when the JSON response cannot be parsed.
- **Interactive missing details:** Tap missing-information chips to populate a follow-up question.
- **Local persistence:** Saves conversations using Hive CE.
- **Chat history:** Browse and search previously saved conversations.
- **Long conversation testing:** Generates 1,000 debug messages to test scrolling performance.

## Technology Stack

| Technology | Purpose                          |
|------------|----------------------------------|
| Flutter    | Cross-platform UI                |
| Dart       | Application programming language |
| Riverpod   | State management                 |
| Hive CE    | Local persistence                |
| GoRouter   | Navigation dependency            |
| UUID       | Unique message and chat IDs      |
| Material 3 | UI design                        |

## Architecture

The application uses a feature-first folder structure with lightweight separation between
presentation, domain, and data responsibilities.

```text
lib/
├── app/
│   ├── app.dart
│   └── router.dart
├── core/
│   ├── constants/
│   ├── theme/
│   └── utils/
├── features/
│   ├── chat/
│   │   ├── data/
│   │   │   ├── models/
│   │   │   ├── services/
│   │   │   └── repositories/
│   │   ├── domain/
│   │   │   └── repositories/
│   │   └── presentation/
│   │       ├── providers/
│   │       ├── screens/
│   │       └── widgets/
│   └── history/
│       └── presentation/
└── shared/
    └── widgets/
```

### Key implementation decisions

- Riverpod manages application state.
- Dart streams handle incremental AI responses.
- Stream subscriptions are cancelled when the user stops generation.
- An independent parser handles structured JSON extraction.
- Hive CE stores complete conversations locally as JSON strings.
- Repository abstraction separates storage operations from UI and state management.
- The mock AI service makes the application usable without an external API.

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- An emulator or physical device

### Installation

Clone the repository:

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
```

Navigate into the project:

```bash
cd vetifi_assistant
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

## Running Tests

Run the complete test suite:

```bash
flutter test
```

Run the JSON parser tests:

```bash
flutter test test/features/chat/data/services/case_details_parser_test.dart
```

Run the chat widget test:

```bash
flutter test test/features/chat/presentation/chat_screen_test.dart
```

Run static analysis:

```bash
flutter analyze
```

The tests cover valid JSON, malformed JSON, incomplete JSON, and cancellation of an ongoing chat
response.

## Mock AI Service

The application uses a mock AI service instead of a real AI API.

It simulates:

- Incremental response chunks with delays.
- Random network failures.
- Malformed or truncated JSON responses.

This allows the streaming, error-handling, retry, cancellation, and parsing workflows to be
demonstrated without external services or API credentials.

## Debugging Long Conversations

Use the debug button in the chat screen to generate 1,000 messages in a conversation.

This feature helps demonstrate lazy list rendering and test scrolling behavior with larger
conversations.

## Demo

**Demo video:** Add your public demo video link here.

The demonstration should cover:

1. Sending a veterinary case note and receiving a streamed response.
2. Stopping an ongoing response.
3. Network failure and retry.
4. Handling malformed JSON.
5. Loading and scrolling through 1,000 messages.
6. Persistence after restarting the application.

## AI Tools Used

**ChatGPT (OpenAI)** was used as a development assistance tool throughout this project.

It helped with:

- Planning the feature-first project structure and application architecture.
- Understanding stream-based response generation and cancellation.
- Implementing and debugging JSON parsing and error-handling logic.
- Preparing unit tests and widget tests.
- Troubleshooting error .
- Generate Logo of app.

AI-generated suggestions and code were reviewed, tested, and adapted during development. The
implementation and final technical decisions were validated against the assignment requirements.

## Limitations

- Uses simulated AI responses rather than a production AI backend.
- Does not provide veterinary diagnosis or treatment recommendations.
- Local conversations are stored on the device.
- The mock service is intended for development and demonstration purposes.

## License

This project was developed as a Flutter internship take-home assignment.