import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../../data/repositories/hive_chat_repository.dart';
import '../../domain/repositories/chat_repository.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final chatBox = Hive.box<String>('chats');

  return HiveChatRepository(chatBox);
});
