import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_constants.dart';
import 'package:hope_connect_ai_app/app/modules/home/models/chat_message_model.dart';
import 'package:hope_connect_ai_app/app/modules/home/models/chat_session_model.dart';
import 'package:hope_connect_ai_app/app/utils/utils.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/api_class.dart';
import '../../../core/http_client/client.dart';
import '../../edit_profile/controllers/edit_profile_controller.dart';
import '../utils/address_utils.dart';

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
  String userAddress = 'no address found';
  var isLoggedIn = false.obs;  // Reactive login state

  @override
  void onInit() async {
    super.onInit();
    // Initialize login status on app startup
    isLoggedIn.value = await Utils.isLogin();

    if (isLoggedIn.value) {
      await _profileResponse(); // Fetch profile data if logged in
      _fetchPreviousSessions(); // Fetch chat sessions
      startNewSession(); // Start new session on app launch
      userAddress = await fetchUserAddress(); // Fetch user address if logged in
      print('User Address is: $userAddress');

    }

  }

  @override
  void onClose() {
    textController.dispose();
    scrollController.dispose();
    isLoggedIn.value = false;
    chatSessions.clear();
    super.onClose();
  }

  // Fetch chat sessions from the server
  void _fetchPreviousSessions() async {
    isLoading.value = true;
    try {
      final response = await client.get(endPoint: ApiService.chatSessions);

      if (response is List && response.isNotEmpty) {
        final fetchedSessions = response.map<ChatSessionModel>((json) {
          return ChatSessionModel.fromJson(json);
        }).toList();
        chatSessions.assignAll(fetchedSessions);
      } else {
        Get.snackbar("Error", "No chat sessions found.", snackPosition: SnackPosition.TOP);
      }
    } catch (e) {
      print("Error fetching chat sessions: $e");
      Get.snackbar("Error", "Failed to fetch chat sessions: $e", snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false;
    }
  }

  // Fetch user profile details from the server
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

  // Handle new session creation
  void startNewSession() {
    chatMessages.clear();
  }

  // Select a chat session from the list
  void onSelectSession(ChatSessionModel session) {
    chatMessages.clear();
    Get.back(); // Close the drawer
  }

  // Handle initial prompt from the user
  void handleInitialPrompt(String prompt) {
    textController.text = prompt;
    sendMessage();
  }

  // Send a message to the chat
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

  // Scroll to the bottom of the chat window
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
