class ChatSessionModel {
  final String id;
  final String title;
  final String? userEmail; // nullable
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;
  final int messageCount;
  final LastMessage? lastMessage; // nullable

  ChatSessionModel({
    required this.id,
    required this.title,
    this.userEmail,
    required this.createdAt,
    required this.updatedAt,
    required this.isActive,
    required this.messageCount,
    this.lastMessage,
  });

  factory ChatSessionModel.fromJson(Map<String, dynamic> json) {
    return ChatSessionModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      userEmail: json['user_email'], // can be null
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      isActive: json['is_active'] ?? true,
      messageCount: json['message_count'] ?? 0,
      lastMessage: json['last_message'] != null
          ? LastMessage.fromJson(json['last_message'])
          : null,
    );
  }
}
class LastMessage {
  final String content;
  final String role;
  final DateTime timestamp;

  LastMessage({
    required this.content,
    required this.role,
    required this.timestamp,
  });

  factory LastMessage.fromJson(Map<String, dynamic> json) {
    return LastMessage(
      content: json['content'] ?? '',
      role: json['role'] ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
    );
  }
}
