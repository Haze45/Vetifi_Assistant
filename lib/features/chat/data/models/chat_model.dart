import 'message_model.dart';

class ChatModel {
  final String id;
  final String title;
  final List<MessageModel> messages;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ChatModel({
    required this.id,
    required this.title,
    required this.messages,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'messages': messages.map((message) => message.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      id: json['id'] as String,
      title: json['title'] as String,

      messages: (json['messages'] as List)
          .map(
            (message) => MessageModel.fromJson(
              Map<String, dynamic>.from(message as Map),
            ),
          )
          .toList(),

      createdAt: DateTime.parse(json['createdAt'] as String),

      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  ChatModel copyWith({
    String? title,
    List<MessageModel>? messages,
    DateTime? updatedAt,
  }) {
    return ChatModel(
      id: id,
      title: title ?? this.title,
      messages: messages ?? this.messages,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
