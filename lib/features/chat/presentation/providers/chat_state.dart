import '../../data/models/message_model.dart';

class ChatState {
  final List<MessageModel> messages;
  final bool isGenerating;
  final String? error;

  final String? chatId;
  final String chatTitle;
  final DateTime? createdAt;

  const ChatState({
    this.messages = const [],
    this.isGenerating = false,
    this.error,
    this.chatId,
    this.chatTitle = '',
    this.createdAt,
  });

  ChatState copyWith({
    List<MessageModel>? messages,
    bool? isGenerating,
    String? error,
    bool clearError = false,
    String? chatId,
    String? chatTitle,
    DateTime? createdAt,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isGenerating: isGenerating ?? this.isGenerating,
      error: clearError ? null : error ?? this.error,
      chatId: chatId ?? this.chatId,
      chatTitle: chatTitle ?? this.chatTitle,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
