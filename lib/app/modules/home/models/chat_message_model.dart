import 'package:hope_connect_ai_app/app/config/app_constants.dart';

class ChatMessageModel {
  final String content;
  final MessageType type;
  final bool isUser;

  ChatMessageModel({
    required this.content,
    required this.type,
    required this.isUser,
  });
}