import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../history/presentation/screens/history_screen.dart';
import '../../data/models/message_model.dart';
import '../providers/chat_providers.dart';
import '../widgets/case_details_card.dart';
import '../widgets/chat_input.dart';
import '../widgets/message_bubble.dart';
import '../widgets/streaming_indicator.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();

  final ScrollController _scrollController = ScrollController();

  void _sendMessage(String text) {
    ref.read(chatControllerProvider.notifier).sendMessage(text);

    _messageController.clear();
  }

  void _stopGeneration() {
    ref.read(chatControllerProvider.notifier).stopGeneration();
  }

  void _retryMessage() {
    ref.read(chatControllerProvider.notifier).retryLastMessage();
  }

  void _handleMissingItem(String item) {
    final question = 'Could you provide the $item?';

    _messageController.text = question;

    _messageController.selection = TextSelection.collapsed(
      offset: question.length,
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatControllerProvider);

    final messages = chatState.messages;
    final isGenerating = chatState.isGenerating;

    // Automatically scroll when messages or streamed content change.
    ref.listen(chatControllerProvider, (previous, next) {
      if (previous?.messages != next.messages) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!_scrollController.hasClients) return;

          _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        });
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.pets_rounded),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Vetifi Assistant', style: TextStyle(fontSize: 18)),
                Text('Case Notes Assistant', style: TextStyle(fontSize: 11)),
              ],
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Chat history',
            icon: const Icon(Icons.history_rounded),
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const HistoryScreen()));
            },
          ),

          IconButton(
            tooltip: 'New chat',
            icon: const Icon(Icons.add_comment_outlined),
            onPressed: () {
              if (chatState.isGenerating) return;

              ref.read(chatControllerProvider.notifier).startNewChat();

              _messageController.clear();
            },
          ),
          IconButton(
            tooltip: 'Load 1,000 debug messages',
            icon: const Icon(Icons.bug_report_outlined),
            onPressed: chatState.isGenerating
                ? null
                : () {
                    ref
                        .read(chatControllerProvider.notifier)
                        .loadDebugMessages(count: 1000);
                  },
          ),
        ],
      ),

      body: Column(
        children: [
          // Chat messages or welcome screen.
          Expanded(
            child: messages.isEmpty
                ? _buildWelcomeScreen()
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (message.role == MessageRole.assistant &&
                              message.status == MessageStatus.streaming &&
                              message.content.isEmpty)
                            const StreamingIndicator()
                          else
                            MessageBubble(message: message),

                          if (message.role == MessageRole.assistant &&
                              message.caseDetails != null)
                            CaseDetailsCard(
                              details: message.caseDetails!,
                              onMissingItemTap: _handleMissingItem,
                            ),

                          if (message.role == MessageRole.assistant &&
                              message.status == MessageStatus.completed &&
                              message.caseDetails == null &&
                              message.content.contains('{'))
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 16,
                                right: 16,
                                bottom: 12,
                              ),
                              child: Text(
                                'Case details could not be read.',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .error,
                                    ),
                              ),
                            ),

                          if (message.role == MessageRole.assistant &&
                              message.status == MessageStatus.failed)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton(
                                onPressed: isGenerating ? null : _retryMessage,
                                child: const Text('Retry'),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
          ),

          // Display errors returned by the controller.
          if (chatState.error != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Theme.of(context).colorScheme.errorContainer,
              child: Text(
                'Something went wrong. Please try again.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),

          // Stop generation button.
          if (isGenerating)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton.icon(
                onPressed: _stopGeneration,
                icon: const Icon(Icons.stop_rounded),
                label: const Text('Stop generating'),
              ),
            ),

          // Message input.
          ChatInput(controller: _messageController, onSend: _sendMessage),
        ],
      ),
    );
  }

  Widget _buildWelcomeScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.pets_rounded,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 20),
            Text(
              'Welcome to Vetifi',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Enter a veterinary case note to get started.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
