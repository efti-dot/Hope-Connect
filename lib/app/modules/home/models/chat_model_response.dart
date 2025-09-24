import 'chat_message_model.dart';

enum MessageType { text, map }

class ChatMessageModel {
  final String content;
  final bool isUser;
  final MessageType type;

  ChatMessageModel({
    required this.content,
    required this.isUser,
    this.type = MessageType.text,
  });

  factory ChatMessageModel.fromChatResponse(ChatResponse response) {
    final urlRegex = RegExp(r'https?://[^\s]+');
    final hasMap = urlRegex.hasMatch(response.response);

    return ChatMessageModel(
      content: response.response,
      isUser: false,
      type: hasMap ? MessageType.map : MessageType.text,
    );
  }

  @override
  String toString() =>
      'ChatMessageModel(content: $content, isUser: $isUser, type: $type)';
}
