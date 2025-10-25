class ApiResponse {
  final bool success;
  final int statusCode;
  final String message;
  final DateTime timestamp;
  final ChatResponse? chatResponse;

  ApiResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.timestamp,
    this.chatResponse,
  });

  ApiResponse copyWith({
    bool? success,
    int? statusCode,
    String? message,
    DateTime? timestamp,
    ChatResponse? chatResponse,
  }) {
    return ApiResponse(
      success: success ?? this.success,
      statusCode: statusCode ?? this.statusCode,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      chatResponse: chatResponse ?? this.chatResponse,
    );
  }

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      chatResponse: json['data'] != null
          ? ChatResponse.fromJson(json['data'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'statusCode': statusCode,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'data': chatResponse?.toJson(),
    };
  }
}

class ChatResponse {
  final String response;
  final String sessionId;
  final List<String>? keywords;
  final bool contextUsed;
  final double responseTime;

  ChatResponse({
    required this.response,
    required this.sessionId,
    this.keywords,
    required this.contextUsed,
    required this.responseTime,
  });

  ChatResponse copyWith({
    String? response,
    String? sessionId,
    List<String>? keywords,
    bool? contextUsed,
    double? responseTime,
  }) {
    return ChatResponse(
      response: response ?? this.response,
      sessionId: sessionId ?? this.sessionId,
      keywords: keywords ?? this.keywords,
      contextUsed: contextUsed ?? this.contextUsed,
      responseTime: responseTime ?? this.responseTime,
    );
  }

  factory ChatResponse.fromJson(Map<String, dynamic> json) {
    final assistantMessage = json['assistant_message'];
    return ChatResponse(
      response: assistantMessage['content'] as String,
      sessionId: json['session_id'] as String,
      keywords: assistantMessage['keywords'] != null
          ? List<String>.from(assistantMessage['keywords'])
          : null,
      contextUsed: assistantMessage['context_used'] as bool,
      responseTime: assistantMessage['response_time'] != null
          ? (assistantMessage['response_time'] as num).toDouble()
          : 0.0, // or null if you make responseTime nullable
    );
  }


  Map<String, dynamic> toJson() {
    return {
      'response': response,
      'session_id': sessionId,
      'keywords': keywords,
      'context_used': contextUsed,
      'response_time': responseTime,
    };
  }
}
