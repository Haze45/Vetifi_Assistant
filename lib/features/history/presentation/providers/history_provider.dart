import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../chat/data/models/chat_model.dart';
import '../../../chat/presentation/providers/chat_repository_provider.dart';

final chatHistoryProvider = FutureProvider<List<ChatModel>>((ref) async {
  final repository = ref.watch(chatRepositoryProvider);

  return repository.getAllChats();
});
