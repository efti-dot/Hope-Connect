// lib/app/modules/home/controllers/home_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_constants.dart';
import 'package:hope_connect_ai_app/app/modules/home/models/chat_message_model.dart';
import 'package:hope_connect_ai_app/app/modules/home/models/chat_session_model.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/api_class.dart';
import '../../../core/http_client/client.dart';
import '../../edit_profile/controllers/edit_profile_controller.dart';

class HomeController extends GetxController {
  final chatSessions = <ChatSessionModel>[].obs;
  final chatMessages = <ChatMessageModel>[].obs;
  final TextEditingController textController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  var pickedImage = Rx<XFile?>(null); // For profile image
  final isLoading = false.obs; // Loading state
  final BaseApiClient client = BaseApiClient();
  final ApiService baseUrl = ApiService();
  var userProfileResponse = Rxn<UserProfile>();

  @override
  void onInit() {
    super.onInit();
    _profileResponse();
    _fetchPreviousSessions();
    startNewSession();
  }

  @override
  void onClose() {
    textController.dispose();
    scrollController.dispose();
    super.onClose();
  }

  void _fetchPreviousSessions() async {
    isLoading.value = true;  // Show loading indicator

    try {
      // Fetching the chat sessions from the server
      final response = await client.get(endPoint: ApiService.chatSessions);

      // If response is successful, process it
      if (response is List && response.isNotEmpty) {
        // Mapping the response to the ChatSessionModel
        final fetchedSessions = response.map<ChatSessionModel>((json) {
          return ChatSessionModel.fromJson(json);
        }).toList();

        // Assign the fetched sessions to the chatSessions observable
        chatSessions.assignAll(fetchedSessions);
      } else {
        Get.snackbar("Error", "No chat sessions found.", snackPosition: SnackPosition.TOP);
      }
    } catch (e) {
      // Handle exceptions and display error messages
      print("Error fetching chat sessions: $e");
      Get.snackbar("Error", "Failed to fetch chat sessions: $e", snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false; // End loading state
    }
  }

// Fetch profile details from the server
  Future<void> _profileResponse() async {
    isLoading.value = true;
    try {
      final response = await client.get(endPoint: ApiService.userProfileEndpoint);

      final profileResponse = ProfileResponse.fromJson(response);
      if (profileResponse.data != null) {
        userProfileResponse.value = profileResponse.data;
      } else {
        print("No profile data found");
      }
    } catch (e) {
      print("Profile Fetch Failed: $e");
      Get.snackbar("Error", "Profile Fetch Failed: $e", snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false;
    }
  }

  void startNewSession() {
    chatMessages.clear();
    // Add a new session and prepend it to the list
    //chatSessions.insert(0, ChatSessionModel(id: UniqueKey().toString(), title: 'New Chat', createdAt: DateTime.now()));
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