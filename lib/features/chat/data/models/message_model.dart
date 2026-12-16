import 'case_details_model.dart';

enum MessageRole { user, assistant }

enum MessageStatus { sending, streaming, completed, failed, stopped }

class MessageModel {
  final String id;
  final MessageRole role;
  final String content;
  final DateTime createdAt;
  final MessageStatus status;
  final CaseDetailsModel? caseDetails;

  const MessageModel({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
    this.status = MessageStatus.completed,
    this.caseDetails,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'role': role.name,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'status': status.name,
      'caseDetails': caseDetails?.toJson(),
    };
  }

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    final caseJson = json['caseDetails'];

    return MessageModel(
      id: json['id'] as String,

      role: MessageRole.values.firstWhere((e) => e.name == json['role']),

      content: json['content'] as String,

      createdAt: DateTime.parse(json['createdAt'] as String),

      status: MessageStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => MessageStatus.completed,
      ),

      caseDetails: caseJson == null
          ? null
          : CaseDetailsModel.fromJson(
              Map<String, dynamic>.from(caseJson as Map),
            ),
    );
  }

  MessageModel copyWith({
    String? content,
    MessageStatus? status,
    CaseDetailsModel? caseDetails,
  }) {
    return MessageModel(
      id: id,
      role: role,
      content: content ?? this.content,
      createdAt: createdAt,
      status: status ?? this.status,
      caseDetails: caseDetails ?? this.caseDetails,
    );
  }
}
