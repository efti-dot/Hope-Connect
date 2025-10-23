import 'chat_message_model.dart';

class ChatMessageModel {
  final String content;
  final bool isUser;

  ChatMessageModel({
    required this.content,
    required this.isUser,
  });

  factory ChatMessageModel.fromChatResponse(ChatResponse response) {
    // Use the new location extractor with your keywords
    return ChatMessageModel(
      content: response.response,
      isUser: false,
    );
  }

  @override
  String toString() =>
      'ChatMessageModel(content: $content, isUser: $isUser,)';
}
