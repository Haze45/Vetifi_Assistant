import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vetifi_assistant/app/app.dart';
import 'package:vetifi_assistant/features/chat/data/models/chat_model.dart';
import 'package:vetifi_assistant/features/chat/domain/repositories/chat_repository.dart';
import 'package:vetifi_assistant/features/chat/presentation/providers/chat_repository_provider.dart';

class FakeChatRepository implements ChatRepository {
  @override
  Future<void> saveChat(ChatModel chat) async {}

  @override
  Future<ChatModel?> getChat(String chatId) async => null;

  @override
  Future<List<ChatModel>> getAllChats() async => [];
}

void main() {
  testWidgets('App navigates from Splash to Chat screen', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatRepositoryProvider.overrideWith((ref) => FakeChatRepository()),
        ],
        child: const VetifiApp(),
      ),
    );

    // Initially, the Splash screen should be visible.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Wait for the splash screen's one-second navigation delay.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    // Verify that the Chat screen is displayed.
    expect(find.text('Vetifi Assistant'), findsOneWidget);
    expect(find.text('Case Notes Assistant'), findsOneWidget);
  });
}
