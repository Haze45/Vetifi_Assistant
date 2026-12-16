import 'dart:convert';

import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../models/chat_model.dart';
import '../../domain/repositories/chat_repository.dart';

class HiveChatRepository implements ChatRepository {
  final Box<String> _chatBox;

  HiveChatRepository(this._chatBox);

  @override
  Future<void> saveChat(ChatModel chat) async {
    final jsonString = jsonEncode(chat.toJson());

    await _chatBox.put(chat.id, jsonString);
  }

  @override
  Future<ChatModel?> getChat(String chatId) async {
    final jsonString = _chatBox.get(chatId);

    if (jsonString == null) {
      return null;
    }

    try {
      final jsonMap = jsonDecode(jsonString);

      if (jsonMap is! Map<String, dynamic>) {
        return null;
      }

      return ChatModel.fromJson(jsonMap);
    } catch (_) {
      // Ignore an invalid stored record instead of crashing.
      return null;
    }
  }

  @override
  Future<List<ChatModel>> getAllChats() async {
    final chats = <ChatModel>[];

    for (final jsonString in _chatBox.values) {
      try {
        final jsonMap = jsonDecode(jsonString);

        if (jsonMap is Map<String, dynamic>) {
          chats.add(ChatModel.fromJson(jsonMap));
        }
      } catch (_) {
        // Skip invalid records.
      }
    }

    chats.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return chats;
  }
}
