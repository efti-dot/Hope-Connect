// lib/app/modules/home/controllers/home_controller.dart

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hope_connect_ai_app/app/modules/home/models/chat_session_model.dart';
import 'package:hope_connect_ai_app/app/utils/utils.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/api_class.dart';
import '../../../core/http_client/client.dart';
import '../../edit_profile/controllers/edit_profile_controller.dart';
import '../models/chat_message_model.dart';
import '../models/chat_model_response.dart';
import '../models/specific_session_response.dart';
import '../utils/address_utils.dart';

class HomeController extends GetxController {
  final chatSessions = <ChatSessionModel>[].obs;
  final chatMessages = <ChatMessageModel>[].obs;
  final TextEditingController textController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  final chatSpecificSessions = <ChatSession>[].obs;

  var pickedImage = Rx<XFile?>(null); // For profile image
  final isLoading = false.obs; // Loading state
  final BaseApiClient client = BaseApiClient();
  final ApiService baseUrl = ApiService();
  var userProfileResponse = Rxn<UserProfile>();
  http.Client? _httpClient;
  String userAddress = 'no address found';
  var isLoggedIn = false.obs; // Reactive login state

  @override
  void onInit() async {
    super.onInit();
    // Initialize login status on app startup
    isLoggedIn.value = await Utils.isLogin();

    if (isLoggedIn.value) {
      await _profileResponse(); // Fetch profile data if logged in
      fetchPreviousSessions(); // Fetch chat sessions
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
  void fetchPreviousSessions() async {
    isLoading.value = true; // Show loading indicator

    try {
      final response = await client.get(endPoint: ApiService.chatSessions);

      if (response is List && response.isNotEmpty) {
        final fetchedSessions = response.map<ChatSessionModel>((json) {
          return ChatSessionModel.fromJson(json);
        }).toList();
        chatSessions.assignAll(fetchedSessions);
      } else {
        /*Get.snackbar(
          "Error",
          "No chat sessions found.",
          snackPosition: SnackPosition.TOP,
        );*/
      }
    } catch (e) {
      print("Error fetching chat sessions: $e");
      /*Get.snackbar(
        "Error",
        "Failed to fetch chat sessions: $e",
        snackPosition: SnackPosition.TOP,
      );*/
    } finally {
      isLoading.value = false;
    }
  }

  // Fetch user profile details from the server
  // Fetch profile details from the server
  Future<void> _profileResponse() async {
    isLoading.value = true;
    try {
      final response = await client.get(
        endPoint: ApiService.userProfileEndpoint,
      );

      final profileResponse = ProfileResponse.fromJson(response);
      if (profileResponse.data != null) {
        userProfileResponse.value = profileResponse.data;
      } else {
        print("No profile data found");
      }
    } catch (e) {
      print("Profile Fetch Failed: $e");
      Get.snackbar(
        "Error",
        "Profile Fetch Failed: $e",
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Handle new session creation
  void startNewSession() {
    chatMessages.clear();
  }

  // Select a chat session from the list
  Future<void> onSelectSession(String sessionId) async {
    chatMessages.clear();
    isLoading.value = true;
    try {
      // If your ApiClient already decodes JSON, just call it directly
      final response = await client.get(
        endPoint: "${ApiService.specificChatSessions}$sessionId",
      );

      if (response != null && response['messages'] != null) {
        final messages = response['messages'] as List;

        chatMessages.assignAll(
          messages.map(
            (m) => ChatMessageModel(
              content: m['content'] ?? '',
              isUser: m['role'] == 'user',
              type: _detectMessageType(m['content'] ?? ''),
            ),
          ),
        );
      }
    } catch (e) {
      print("❌ Error loading session: $e");
      isLoading.value = false;
    } finally {
      isLoading.value = false;
      _scrollToBottom();
    }
  }

  MessageType _detectMessageType(String content) {
    final urlRegex = RegExp(r'https?://[^\s]+');
    final mapRegex = RegExp(r'https:\/\/www\.google\.com\/maps');

    if (mapRegex.hasMatch(content)) {
      return MessageType.map;
    } else if (urlRegex.hasMatch(content)) {
      return MessageType.map; // or create another type if you want
    } else {
      return MessageType.text;
    }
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

    // 1️⃣ Add user message immediately
    chatMessages.add(ChatMessageModel(content: messageContent, isUser: true));
    textController.clear();
    _scrollToBottom();

    // 2️⃣ Show "AI typing..."
    final typingMessage = ChatMessageModel(content: '', isUser: false);
    chatMessages.add(typingMessage);
    _scrollToBottom();

    // 3️⃣ Send to backend
    try {
      final response = await http.post(
        Uri.parse(ApiService.baseUrl + ApiService.chat),
        headers: await setHeader(),
        body: jsonEncode({
          "message": messageContent,
          "location": "6050 W Craig Rd, Las Vegas, NV 89130, United States",
        }),
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final chatResponse = ChatResponse.fromJson(decoded['data']);

        // 4️⃣ Simulate typing effect
        final aiText = chatResponse.response;
        String currentText = '';
        for (int i = 0; i < aiText.length; i++) {
          currentText += aiText[i];
          await Future.delayed(Duration(milliseconds: 20));

          // Update the last AI message progressively
          chatMessages[chatMessages.length -
              1] = ChatMessageModel.fromChatResponse(
            chatResponse.copyWith(response: currentText),
          );

          _scrollToBottom();
        }
      } else {
        // Replace typing message with error
        chatMessages[chatMessages.length - 1] = ChatMessageModel(
          content: 'Error: ${response.statusCode}',
          isUser: false,
        );
      }
    } catch (e) {
      chatMessages[chatMessages.length - 1] = ChatMessageModel(
        content: 'Error sending message',
        isUser: false,
      );
      print(e);
    }
  }

  Future<Map<String, String>> setHeader() async {
    //var token = GetStorage().read(ApiService.token);
    final box = GetStorage();
    var token = box.read(ApiService.token);

    if (token != null) {
      return {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };
    } else {
      return {'Content-Type': 'application/json', 'Accept': 'application/json'};
    }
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
