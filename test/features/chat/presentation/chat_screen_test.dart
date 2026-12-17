import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vetifi_assistant/features/chat/data/models/chat_model.dart';
import 'package:vetifi_assistant/features/chat/data/models/message_model.dart';
import 'package:vetifi_assistant/features/chat/data/services/ai_service.dart';
import 'package:vetifi_assistant/features/chat/domain/repositories/chat_repository.dart';
import 'package:vetifi_assistant/features/chat/presentation/providers/chat_providers.dart';
import 'package:vetifi_assistant/features/chat/presentation/providers/chat_repository_provider.dart';
import 'package:vetifi_assistant/features/chat/presentation/screens/chat_screen.dart';

class FakeAIService implements AIService {
  FakeAIService(this.controller);

  final StreamController<String> controller;

  @override
  Stream<String> generateResponse(String prompt) {
    return controller.stream;
  }
}

class FakeChatRepository implements ChatRepository {
  @override
  Future<void> saveChat(ChatModel chat) async {}

  @override
  Future<ChatModel?> getChat(String chatId) async => null;

  @override
  Future<List<ChatModel>> getAllChats() async => [];
}

void main() {
  testWidgets('Stop button cancels streaming response', (tester) async {
    var streamCancelled = false;

    final streamController = StreamController<String>(
      onCancel: () {
        streamCancelled = true;
      },
    );

    final fakeAIService = FakeAIService(streamController);
    final fakeRepository = FakeChatRepository();

    final container = ProviderContainer(
      overrides: [
        aiServiceProvider.overrideWith((ref) => fakeAIService),
        chatRepositoryProvider.overrideWith((ref) => fakeRepository),
      ],
    );

    addTearDown(container.dispose);
    addTearDown(streamController.close);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ChatScreen()),
      ),
    );

    // Enter and send a message.
    await tester.enterText(
      find.byType(TextField),
      'My dog has been eating less than usual.',
    );

    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();

    // Verify that generation has started.
    expect(container.read(chatControllerProvider).isGenerating, isTrue);

    // Send a partial response through the fake AI stream.
    streamController.add('The case note is being reviewed.');
    await tester.pump();

    expect(
      container.read(chatControllerProvider).messages.last.content,
      'The case note is being reviewed.',
    );

    // Tap Stop generating.
    await tester.tap(find.text('Stop generating'));

    // Allow the asynchronous stream cancellation to complete.
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });

    // Rebuild the widget with the updated state.
    await tester.pump();

    final chatState = container.read(chatControllerProvider);
    final assistantMessage = chatState.messages.last;

    // Verify that generation stopped.
    expect(chatState.isGenerating, isFalse);

    // Verify that the assistant message has stopped status.
    expect(assistantMessage.status, MessageStatus.stopped);

    // Verify that the stream subscription was cancelled.
    expect(streamCancelled, isTrue);

    // Verify that no more content is appended after stopping.
    streamController.add(' This content should not appear.');
    await tester.pump();

    expect(
      container.read(chatControllerProvider).messages.last.content,
      'The case note is being reviewed.',
    );
  });
}
