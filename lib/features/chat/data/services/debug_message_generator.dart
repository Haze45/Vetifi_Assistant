import 'package:uuid/uuid.dart';

import '../models/message_model.dart';

class DebugMessageGenerator {
  final Uuid _uuid = const Uuid();

  List<MessageModel> generateMessages({int count = 1000}) {
    final messages = <MessageModel>[];
    final now = DateTime.now();

    for (int i = 0; i < count; i++) {
      final isUserMessage = i.isEven;

      messages.add(
        MessageModel(
          id: _uuid.v4(),
          role: isUserMessage ? MessageRole.user : MessageRole.assistant,
          content: isUserMessage
              ? 'Debug case note ${i + 1}: Dog, approximately 3 years old. '
                    'The owner reports changes in eating habits.'
              : 'Debug assistant response ${i + 1}: '
                    'The case note has been recorded. '
                    'Additional details may be needed to complete the case.',
          createdAt: now.subtract(Duration(minutes: count - i)),
          status: MessageStatus.completed,
        ),
      );
    }

    return messages;
  }
}
