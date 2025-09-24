import 'dart:convert';

/// Top-level function to parse from raw JSON string
ChatSession chatSessionFromJson(String str) =>
    ChatSession.fromJson(json.decode(str));

/// Top-level function to encode to raw JSON string
String chatSessionToJson(ChatSession data) => json.encode(data.toJson());

class ChatSession {
  final String id;
  final String title;
  final String userEmail;
  final String? sessionKey;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;
  final int messageCount;
  final List<Message> messages;

  ChatSession({
    required this.id,
    required this.title,
    required this.userEmail,
    this.sessionKey,
    required this.createdAt,
    required this.updatedAt,
    required this.isActive,
    required this.messageCount,
    required this.messages,
  });

  factory ChatSession.fromJson(Map<String, dynamic> json) => ChatSession(
    id: json["id"],
    title: json["title"],
    userEmail: json["user_email"],
    sessionKey: json["session_key"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
    isActive: json["is_active"],
    messageCount: json["message_count"],
    messages: List<Message>.from(
      json["messages"].map((x) => Message.fromJson(x)),
    ),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "user_email": userEmail,
    "session_key": sessionKey,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
    "is_active": isActive,
    "message_count": messageCount,
    "messages": List<dynamic>.from(messages.map((x) => x.toJson())),
  };

  ChatSession copyWith({
    String? id,
    String? title,
    String? userEmail,
    String? sessionKey,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    int? messageCount,
    List<Message>? messages,
  }) {
    return ChatSession(
      id: id ?? this.id,
      title: title ?? this.title,
      userEmail: userEmail ?? this.userEmail,
      sessionKey: sessionKey ?? this.sessionKey,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      messageCount: messageCount ?? this.messageCount,
      messages: messages ?? this.messages,
    );
  }
}

class Message {
  final String id;
  final String role; // "user" or "assistant"
  final String content;
  final String? location;
  final List<String> keywords;
  final DateTime timestamp;
  final bool contextUsed;
  final double? responseTime;

  Message({
    required this.id,
    required this.role,
    required this.content,
    this.location,
    required this.keywords,
    required this.timestamp,
    required this.contextUsed,
    this.responseTime,
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
    id: json["id"],
    role: json["role"],
    content: json["content"],
    location: json["location"],
    keywords: List<String>.from(json["keywords"].map((x) => x)),
    timestamp: DateTime.parse(json["timestamp"]),
    contextUsed: json["context_used"],
    responseTime: json["response_time"] != null
        ? (json["response_time"] as num).toDouble()
        : null,
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "role": role,
    "content": content,
    "location": location,
    "keywords": List<dynamic>.from(keywords.map((x) => x)),
    "timestamp": timestamp.toIso8601String(),
    "context_used": contextUsed,
    "response_time": responseTime,
  };

  Message copyWith({
    String? id,
    String? role,
    String? content,
    String? location,
    List<String>? keywords,
    DateTime? timestamp,
    bool? contextUsed,
    double? responseTime,
  }) {
    return Message(
      id: id ?? this.id,
      role: role ?? this.role,
      content: content ?? this.content,
      location: location ?? this.location,
      keywords: keywords ?? this.keywords,
      timestamp: timestamp ?? this.timestamp,
      contextUsed: contextUsed ?? this.contextUsed,
      responseTime: responseTime ?? this.responseTime,
    );
  }
}
