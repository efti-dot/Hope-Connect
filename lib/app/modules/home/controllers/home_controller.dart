// lib/app/modules/home/controllers/home_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_constants.dart';
import 'package:hope_connect_ai_app/app/modules/home/models/chat_message_model.dart';
import 'package:hope_connect_ai_app/app/modules/home/models/chat_session_model.dart';

class HomeController extends GetxController {
  final chatSessions = <ChatSessionModel>[].obs;
  final chatMessages = <ChatMessageModel>[].obs;
  final TextEditingController textController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  @override
  void onInit() {
    super.onInit();
    _fetchPreviousSessions();
    startNewSession();
  }

  @override
  void onClose() {
    textController.dispose();
    scrollController.dispose();
    super.onClose();
  }

  void _fetchPreviousSessions() {
    chatSessions.addAll([
      ChatSessionModel(id: '1', title: 'Meal search', createdAt: DateTime.now().subtract(const Duration(days: 1))),
      ChatSessionModel(id: '2', title: 'Weather query', createdAt: DateTime.now().subtract(const Duration(hours: 5))),
    ]);
  }

  void startNewSession() {
    chatMessages.clear();
    // Add a new session and prepend it to the list
    chatSessions.insert(0, ChatSessionModel(id: UniqueKey().toString(), title: 'New Chat', createdAt: DateTime.now()));
  }

  void onSelectSession(ChatSessionModel session) {
    // Logic to load chat history for the selected session
    chatMessages.clear();
    Get.back(); // Close the drawer
  }

  void handleInitialPrompt(String prompt) {
    textController.text = prompt;
    sendMessage();
  }

  void sendMessage() async {
    final messageContent = textController.text.trim();
    if (messageContent.isEmpty) return;

    chatMessages.add(ChatMessageModel(
      content: messageContent,
      type: MessageType.text,
      isUser: true,
    ));

    textController.clear();
    _scrollToBottom();

    await Future.delayed(const Duration(milliseconds: 500));

    final isMapQuery = messageContent.toLowerCase().contains('map');

    chatMessages.add(ChatMessageModel(
      content: isMapQuery ? 'https://www.google.com/maps/search/?api=1&query=$messageContent' : 'Here is the response for "$messageContent"',
      type: isMapQuery ? MessageType.map : MessageType.text,
      isUser: false,
    ));

    _scrollToBottom();
  }

  void _scrollToBottom() {
    if (scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }
}