import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/message_model.dart';
import '../../data/services/ai_service.dart';
import '../../data/services/case_details_parser.dart';
import 'ai_service_provider.dart';
import 'chat_state.dart';

class ChatController extends Notifier<ChatState> {
  late AIService _aiService;
  final CaseDetailsParser _caseDetailsParser = CaseDetailsParser();

  StreamSubscription<String>? _subscription;

  String? _activeAssistantMessageId;

  int _requestId = 0;

  final Uuid _uuid = const Uuid();

  @override
  ChatState build() {
    _aiService = ref.watch(aiServiceProvider);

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

    final userMessage = MessageModel(
      id: _uuid.v4(),
      role: MessageRole.user,
      content: prompt,
      createdAt: DateTime.now(),
      status: MessageStatus.completed,
    );

    final assistantMessage = MessageModel(
      id: _uuid.v4(),
      role: MessageRole.assistant,
      content: '',
      createdAt: DateTime.now(),
      status: MessageStatus.streaming,
    );

    state = state.copyWith(
      messages: [...state.messages, userMessage, assistantMessage],
      isGenerating: true,
      clearError: true,
    );

    _startStreaming(prompt: prompt, assistantMessageId: assistantMessage.id);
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
  }

  // --------------------------------------------------
  // STOP GENERATION
  // --------------------------------------------------

  Future<void> stopGeneration() async {
    if (!state.isGenerating) return;

    _requestId++;

    final messageId = _activeAssistantMessageId;
    final subscription = _subscription;

    _subscription = null;
    _activeAssistantMessageId = null;

    await subscription?.cancel();

    if (messageId == null) {
      state = state.copyWith(isGenerating: false);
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

    _startStreaming(
      prompt: userMessage.content,
      assistantMessageId: failedAssistant.id,
    );
  }
}
