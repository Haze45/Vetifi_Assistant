import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../history/presentation/providers/history_provider.dart';
import '../../data/models/chat_model.dart';
import '../../data/models/message_model.dart';
import '../../data/services/ai_service.dart';
import '../../data/services/case_details_parser.dart';
import '../../data/services/debug_message_generator.dart';
import '../../domain/repositories/chat_repository.dart';
import 'ai_service_provider.dart';
import 'chat_repository_provider.dart';
import 'chat_state.dart';

class ChatController extends Notifier<ChatState> {
  late AIService _aiService;
  late ChatRepository _chatRepository;

  final CaseDetailsParser _caseDetailsParser = CaseDetailsParser();

  StreamSubscription<String>? _subscription;

  String? _activeAssistantMessageId;

  int _requestId = 0;

  final Uuid _uuid = const Uuid();

  // Keeps Hive writes in order.
  Future<void> _saveQueue = Future<void>.value();

  Future<void> loadChat(ChatModel chat) async {
    if (state.isGenerating) {
      await stopGeneration();
    }

    final restoredMessages = chat.messages.map((message) {
      if (message.status == MessageStatus.streaming ||
          message.status == MessageStatus.sending) {
        return message.copyWith(status: MessageStatus.stopped);
      }

      return message;
    }).toList();

    state = ChatState(
      chatId: chat.id,
      chatTitle: chat.title,
      createdAt: chat.createdAt,
      messages: restoredMessages,
      isGenerating: false,
    );
  }

  Future<void> loadDebugMessages({int count = 1000}) async {
    if (state.isGenerating) return;

    final now = DateTime.now();
    final generator = DebugMessageGenerator();
    final debugMessages = generator.generateMessages(count: count);

    state = state.copyWith(
      chatId: state.chatId ?? _uuid.v4(),
      chatTitle: state.chatId == null ? 'Debug Conversation' : state.chatTitle,
      createdAt: state.createdAt ?? now,
      messages: [...state.messages, ...debugMessages],
    );

    await _saveCurrentChat();
  }

  void startNewChat() {
    if (state.isGenerating) {
      return;
    }

    state = const ChatState();
  }

  @override
  ChatState build() {
    _aiService = ref.watch(aiServiceProvider);
    _chatRepository = ref.watch(chatRepositoryProvider);

    ref.onDispose(() {
      _requestId++;
      _subscription?.cancel();
    });

    return const ChatState();
  }

  // --------------------------------------------------
  // SEND MESSAGE
  // --------------------------------------------------

  void sendMessage(String text) {
    final prompt = text.trim();

    if (prompt.isEmpty || state.isGenerating) {
      return;
    }

    final now = DateTime.now();

    // Reuse the current chat ID or create a new one.
    final chatId = state.chatId ?? _uuid.v4();

    final createdAt = state.createdAt ?? now;

    // Use the first user message as the chat title.
    final chatTitle = state.chatTitle.isEmpty
        ? _createChatTitle(prompt)
        : state.chatTitle;

    final userMessage = MessageModel(
      id: _uuid.v4(),
      role: MessageRole.user,
      content: prompt,
      createdAt: now,
      status: MessageStatus.completed,
    );

    final assistantMessage = MessageModel(
      id: _uuid.v4(),
      role: MessageRole.assistant,
      content: '',
      createdAt: now,
      status: MessageStatus.streaming,
    );

    state = state.copyWith(
      chatId: chatId,
      chatTitle: chatTitle,
      createdAt: createdAt,
      messages: [...state.messages, userMessage, assistantMessage],
      isGenerating: true,
      clearError: true,
    );

    // Save the conversation immediately.
    _saveCurrentChat();

    _startStreaming(prompt: prompt, assistantMessageId: assistantMessage.id);
  }

  // --------------------------------------------------
  // CREATE CHAT TITLE
  // --------------------------------------------------

  String _createChatTitle(String prompt) {
    const maxLength = 40;

    if (prompt.length <= maxLength) {
      return prompt;
    }

    return '${prompt.substring(0, maxLength)}...';
  }

  // --------------------------------------------------
  // SAVE CURRENT CHAT
  // --------------------------------------------------

  Future<void> _saveCurrentChat() async {
    final chatId = state.chatId;
    final createdAt = state.createdAt;

    if (chatId == null || createdAt == null) {
      return;
    }

    final chat = ChatModel(
      id: chatId,
      title: state.chatTitle,
      messages: List<MessageModel>.from(state.messages),
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );

    // Queue saves to preserve their order.
    _saveQueue = _saveQueue.then((_) async {
      await _chatRepository.saveChat(chat);
      ref.invalidate(chatHistoryProvider);
    });

    try {
      await _saveQueue;
    } catch (error) {
      // Storage errors should not interrupt chat streaming.
    }
  }

  // --------------------------------------------------
  // START STREAMING
  // --------------------------------------------------

  void _startStreaming({
    required String prompt,
    required String assistantMessageId,
  }) {
    final requestId = ++_requestId;

    _activeAssistantMessageId = assistantMessageId;

    _subscription = _aiService
        .generateResponse(prompt)
        .listen(
          (chunk) {
            if (requestId != _requestId) return;

            _appendChunk(assistantMessageId, chunk);
          },
          onError: (Object error, StackTrace stackTrace) {
            if (requestId != _requestId) return;

            _handleError(assistantMessageId, error);
          },
          onDone: () {
            if (requestId != _requestId) return;

            _handleCompletion(assistantMessageId);
          },
          cancelOnError: true,
        );
  }

  // --------------------------------------------------
  // APPEND RESPONSE CHUNK
  // --------------------------------------------------

  void _appendChunk(String messageId, String chunk) {
    final updatedMessages = state.messages.map((message) {
      if (message.id == messageId) {
        return message.copyWith(
          content: message.content + chunk,
          status: MessageStatus.streaming,
        );
      }

      return message;
    }).toList();

    state = state.copyWith(messages: updatedMessages);
  }

  // --------------------------------------------------
  // HANDLE COMPLETION
  // --------------------------------------------------

  void _handleCompletion(String messageId) {
    final assistantMessage = state.messages.firstWhere(
      (message) => message.id == messageId,
    );

    // Parse the complete response.
    final result = _caseDetailsParser.parse(assistantMessage.content);

    final updatedMessages = state.messages.map((message) {
      if (message.id == messageId) {
        return message.copyWith(
          content: result.plainText,
          caseDetails: result.caseDetails,
          status: MessageStatus.completed,
        );
      }

      return message;
    }).toList();

    _subscription = null;
    _activeAssistantMessageId = null;

    state = state.copyWith(
      messages: updatedMessages,
      isGenerating: false,
      clearError: true,
    );

    // Save the completed response and parsed case details.
    _saveCurrentChat();
  }

  // --------------------------------------------------
  // HANDLE ERROR
  // --------------------------------------------------

  void _handleError(String messageId, Object error) {
    final updatedMessages = state.messages.map((message) {
      if (message.id == messageId) {
        return message.copyWith(status: MessageStatus.failed);
      }

      return message;
    }).toList();

    _subscription = null;
    _activeAssistantMessageId = null;

    state = state.copyWith(
      messages: updatedMessages,
      isGenerating: false,
      error: error.toString(),
    );

    // Save the failed message too.
    _saveCurrentChat();
  }

  // --------------------------------------------------
  // STOP GENERATION
  // --------------------------------------------------

  Future<void> stopGeneration() async {
    if (!state.isGenerating) return;

    // Invalidate pending stream callbacks immediately.
    _requestId++;

    final messageId = _activeAssistantMessageId;
    final subscription = _subscription;

    _subscription = null;
    _activeAssistantMessageId = null;

    await subscription?.cancel();

    if (messageId == null) {
      state = state.copyWith(isGenerating: false);

      _saveCurrentChat();
      return;
    }

    final updatedMessages = state.messages.map((message) {
      if (message.id == messageId) {
        return message.copyWith(status: MessageStatus.stopped);
      }

      return message;
    }).toList();

    state = state.copyWith(
      messages: updatedMessages,
      isGenerating: false,
      clearError: true,
    );

    // Save the partial response and stopped status.
    _saveCurrentChat();
  }

  // --------------------------------------------------
  // RETRY FAILED RESPONSE
  // --------------------------------------------------

  void retryLastMessage() {
    if (state.isGenerating) return;

    final messages = state.messages;

    final assistantIndex = messages.lastIndexWhere(
      (message) =>
          message.role == MessageRole.assistant &&
          message.status == MessageStatus.failed,
    );

    if (assistantIndex == -1) return;

    MessageModel? userMessage;

    for (int i = assistantIndex - 1; i >= 0; i--) {
      if (messages[i].role == MessageRole.user) {
        userMessage = messages[i];
        break;
      }
    }

    if (userMessage == null) return;

    final failedAssistant = messages[assistantIndex];

    final updatedMessages = [...messages];

    updatedMessages[assistantIndex] = failedAssistant.copyWith(
      content: '',
      status: MessageStatus.streaming,
    );

    state = state.copyWith(
      messages: updatedMessages,
      isGenerating: true,
      clearError: true,
    );

    // Save the retry state.
    _saveCurrentChat();

    _startStreaming(
      prompt: userMessage.content,
      assistantMessageId: failedAssistant.id,
    );
  }
}
