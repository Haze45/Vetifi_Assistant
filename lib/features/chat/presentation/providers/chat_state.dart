import '../../data/models/message_model.dart';

class ChatState {
  final List<MessageModel> messages;
  final bool isGenerating;
  final String? error;

  const ChatState({
    this.messages = const [],
    this.isGenerating = false,
    this.error,
  });

  ChatState copyWith({
    List<MessageModel>? messages,
    bool? isGenerating,
    String? error,
    bool clearError = false,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isGenerating: isGenerating ?? this.isGenerating,
      error: clearError ? null : error ?? this.error,
    );
  }
}
