import '../../data/models/chat_model.dart';

abstract class ChatRepository {
  Future<void> saveChat(ChatModel chat);

  Future<ChatModel?> getChat(String chatId);

  Future<List<ChatModel>> getAllChats();
}
