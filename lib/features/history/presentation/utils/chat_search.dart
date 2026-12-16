import '../../../chat/data/models/chat_model.dart';

List<ChatModel> searchChats(List<ChatModel> chats, String query) {
  final normalizedQuery = query.trim().toLowerCase();

  if (normalizedQuery.isEmpty) {
    return chats;
  }

  return chats.where((chat) {
    final titleMatches = chat.title.toLowerCase().contains(normalizedQuery);

    final messageMatches = chat.messages.any(
      (message) => message.content.toLowerCase().contains(normalizedQuery),
    );

    return titleMatches || messageMatches;
  }).toList();
}
