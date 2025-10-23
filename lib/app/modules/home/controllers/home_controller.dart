// lib/app/modules/home/controllers/home_controller.dart

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hope_connect_ai_app/app/modules/home/controllers/navbar_controller.dart';
import 'package:hope_connect_ai_app/app/modules/home/models/chat_session_model.dart';
import 'package:hope_connect_ai_app/app/utils/utils.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/api_class.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/http_client/client.dart';
import '../../edit_profile/controllers/edit_profile_controller.dart';
import '../models/chat_message_model.dart';
import '../models/chat_model_response.dart';
import '../models/location_details_model.dart';
import '../models/specific_session_response.dart';
import '../utils/address_utils.dart';
import 'favorite_controller.dart';

class HomeController extends GetxController {
  final chatSessions = <ChatSessionModel>[].obs;
  final chatMessages = <ChatMessageModel>[].obs;
  final TextEditingController textController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  var locationDetails = LocationDetailsModel().obs;

  final chatSpecificSessions = <ChatSession>[].obs;

  var pickedImage = Rx<XFile?>(null); // For profile image
  final isLoading = false.obs; // Loading state
  final BaseApiClient client = BaseApiClient();
  final ApiService baseUrl = ApiService();
  var userProfileResponse = Rxn<UserProfile>();
  http.Client? _httpClient;
  String userAddress = 'no address found';
  var isLoggedIn = false.obs; // Reactive login state
  String? currentSessionId = null;

  final FavoritesController favoritesController = Get.put(FavoritesController());

  @override
  void onInit() async {
    super.onInit();
    // Initialize login status on app startup
    isLoggedIn.value = await Utils.isLogin();
    userAddress = await fetchUserAddress();

    startNewSession(); // Start new session on app launch
    print('User Address is: $userAddress');
    if (isLoggedIn.value) {
      await profileResponse(); // Fetch profile data if logged in
      fetchPreviousSessions(); // Fetch chat sessions
    }
  }


  Future<void> fetchLocationDetails(String placeId) async {
    print("Base url is : $baseUrl");
    try {
      isLoading(true);

      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/api/search/place-details/?place_id=$placeId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('✅ Response: $data');
        if (data['details'] != null) {
          locationDetails.value = LocationDetailsModel.fromJson(data);
          print('✅ Location details loaded for place_id: $placeId');
        } else {
          throw Exception('Invalid response format: "details" missing');
        }
      } else {
        throw Exception(
            'Failed to load location details (Status: ${response.statusCode})');
      }
    } catch (e) {
      print("❌ Error fetching location details: $e");
      Get.snackbar(
        'Error',
        'Failed to load location details. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
    } finally {
      isLoading(false);
    }
  }



  var savedLocations = <String>[
    "City Mission of Las Vegas",
    "City Mission of Las Vegas",
    "City Mission of Las Vegas",
    "City Mission of Las Vegas"
  ].obs;

  void deleteLocation(int index) {
    savedLocations.removeAt(index);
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
    isLoading.value = true;

    try {
      final response = await client.get(endPoint: ApiService.chatSessions);

      if (response is List && response.isNotEmpty) {
        final fetchedSessions = response.map<ChatSessionModel>((json) {
          return ChatSessionModel.fromJson(json);
        }).toList();
        chatSessions.assignAll(fetchedSessions);
        print("Fetched ${fetchedSessions.length} chat sessions");
        print('Fetched Chat session deleted successfully: $chatSessions');
      } else {

      }
    } catch (e) {
      print("Error fetching chat sessions: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // Fetch user profile details from the server
  // Fetch profile details from the server
  Future<void> profileResponse() async {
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
          backgroundColor: AppColors.background,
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
    currentSessionId = null;
    chatMessages.clear();
  }

  // Select a chat session from the list
  Future<void> onSelectSession(String sessionId) async {

    final c = Get.put(BottomNavController());
    //c.currentIndex = 1;
    if(c.currentIndex != 1){
      c.changeIndex(1);
      await Future.delayed(Duration(milliseconds: 50));
    }

    chatMessages.clear();
    isLoading.value = true;
    try {
      currentSessionId = sessionId;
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
      scrollToBottom();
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


  void sendMessage() async {
    final messageContent = textController.text.trim();
    if (messageContent.isEmpty) return;

    // 1️⃣ Add user message immediately
    chatMessages.add(ChatMessageModel(content: messageContent, isUser: true));
    textController.clear();
    scrollToBottom();

    // 2️⃣ Show "AI typing..."
    final typingMessage = ChatMessageModel(content: '', isUser: false);
    chatMessages.add(typingMessage);
    scrollToBottom();

    try {
      final body = {"message": messageContent, "location": userAddress};

      if (currentSessionId != null) {
        body["session_id"] = currentSessionId!;
      }

      final response = await http.post(
        Uri.parse(ApiService.baseUrl + ApiService.chat),
        headers: await setHeader(),
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final chatResponse = ChatResponse.fromJson(decoded['data']);

        currentSessionId = chatResponse.sessionId;
        String currentText = '';

        for (int i = 0; i < chatResponse.response.length; i++) {
          currentText += chatResponse.response[i];
          await Future.delayed(Duration(milliseconds: 1));

          chatMessages[chatMessages.length - 1] = ChatMessageModel.fromChatResponse(
            chatResponse.copyWith(response: currentText),
          );

          scrollToBottom();
        }
      } else {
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


  void saveLocationToFavorites(LocationInfo locationInfo) {
    favoritesController.addToFavorites(locationInfo);
  }

  void deleteSession(String id) async {
    isLoading.value = true; // Show loading indicator

    try {
      final response = await client.delete(
        endPoint: ApiService.deleteChatSession + id + '/delete/',
      );

      // Assuming `response` is a Map<String, dynamic>
      if (response['success'] == true) {
        // Success response: Chat session deleted successfully
        print('Chat session deleted successfully');
        chatSessions.removeWhere((element) => element.id == id);
        // You can also show a success message here
      } else {
        // Error response: Handle failure (no chat session found)
        print('Error: ${response['message']}');
        // You can show an error message here if needed
      }
    } catch (e) {
      // Handle any network or other errors
      print('Error: $e');
      // You can show an error message here for unexpected errors
    } finally {
      isLoading.value = false; // Hide loading indicator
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
  void scrollToBottom() {
    if (scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
        );
      });
    }
  }
}
