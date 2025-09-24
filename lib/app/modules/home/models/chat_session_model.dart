class ChatSessionModel {
  final String id;
  final String title;
  final String userEmail;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;
  final int messageCount;
  final LastMessage lastMessage;

  ChatSessionModel({
    required this.id,
    required this.title,
    required this.userEmail,
    required this.createdAt,
    required this.updatedAt,
    required this.isActive,
    required this.messageCount,
    required this.lastMessage,
  });

  factory ChatSessionModel.fromJson(Map<String, dynamic> json) {
    return ChatSessionModel(
      id: json['id'],
      title: json['title'],
      userEmail: json['user_email'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      isActive: json['is_active'],
      messageCount: json['message_count'],
      lastMessage: LastMessage.fromJson(json['last_message']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'user_email': userEmail,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_active': isActive,
      'message_count': messageCount,
      'last_message': lastMessage.toJson(),
    };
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
      content: json['content'],
      role: json['role'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'content': content,
      'role': role,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
