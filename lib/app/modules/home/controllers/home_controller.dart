// lib/app/modules/home/controllers/home_controller.dart

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hope_connect_ai_app/app/modules/home/models/chat_session_model.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/api_class.dart';
import '../../../core/http_client/client.dart';
import '../../edit_profile/controllers/edit_profile_controller.dart';
import '../models/chat_message_model.dart';
import '../models/chat_model_response.dart';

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
  http.Client? _httpClient;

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
    isLoading.value = true; // Show loading indicator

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
        Get.snackbar(
          "Error",
          "No chat sessions found.",
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      // Handle exceptions and display error messages
      print("Error fetching chat sessions: $e");
      Get.snackbar(
        "Error",
        "Failed to fetch chat sessions: $e",
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false; // End loading state
    }
  }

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
          "location": "6114 W. Charleston Blvd. Las Vegas, NV 89146",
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
