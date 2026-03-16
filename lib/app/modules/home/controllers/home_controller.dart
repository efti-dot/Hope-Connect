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
import '../../auth/controllers/auth_controller.dart';
import '../../edit_profile/controllers/edit_profile_controller.dart';
import '../../notification/controllers/notification_controller.dart';
import '../models/chat_message_model.dart';
import '../models/chat_model_response.dart';
import '../models/favorite_model.dart';
import '../models/location_details_model.dart';
import '../models/specific_session_response.dart';
import '../utils/address_utils.dart';
import 'favorite_controller.dart';

class HomeController extends GetxController {
  final chatSessions = <ChatSessionModel>[].obs;
  final fetchedFavoriteList = <FavoriteResponse>[].obs;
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
  final RxBool aiDataConsent = false.obs; // AI data sharing consent status
  http.Client? _httpClient;
  String userAddress = 'no address found';
  var isLoggedIn = false.obs; // Reactive login state
  String? currentSessionId = null;

  //final FavoritesController favoritesController = Get.put(FavoritesController());

  final NotificationController notificationController = Get.find();

  AlertItem? get latestAlert => notificationController.latestNotification;

  String get latestAlertTimeAgo => notificationController.latestNotificationTimeAgo;

  @override
  void onInit() async {
    super.onInit();

    // Initialize login status on app startup
    isLoggedIn.value = await Utils.isLogin();
    userAddress = await fetchUserAddress();

    startNewSession(); // Start new session on app launch
    print('User Address is: $userAddress');
    if (isLoggedIn.value) {
      fetchFavoriteList();
      await profileResponse(); // Fetch profile data if logged in
      // Load AI data consent from local storage
      _loadAIConsentFromStorage();
      fetchPreviousSessions(); // Fetch chat sessions
    }
    ever(notificationController.notifications, (_) {
      update(); // Triggers GetBuilder rebuild
    });
  }


  // ✅ Load AI consent from local storage
  void _loadAIConsentFromStorage() {
    final box = GetStorage();
    aiDataConsent.value = box.read('ai_data_consent') ?? false;
    print('Loaded AI consent from storage: ${aiDataConsent.value}');
  }

  void deleteLocation(String id) {
    removeFavorite(id);
    fetchedFavoriteList.removeWhere((element) => element.id==id,);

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



  // Fetch chat sessions from the server
  void fetchPreviousSessions() async {
    isLoading.value = true;
    print('hello 1');

    try {
      final response = await client.get(endPoint: ApiService.chatSessions);
      print('hello 2');
      print('Response Body-> $response');

      // Extract sessions list
      final sessionsList = response['data']['sessions'] as List<dynamic>;

      if (sessionsList.isNotEmpty) {
        print('hello 3');

        final fetchedSessions = sessionsList.map<ChatSessionModel>((json) {
          return ChatSessionModel.fromJson(json);
        }).toList();
        print('hello 4');

        chatSessions.assignAll(fetchedSessions);
        print('hello 5');

        print("Fetched ${fetchedSessions.length} chat sessions");
        print('Fetched Chat session successfully: $chatSessions');
      }

    } catch (e) {
      print("Error fetching chat sessions: $e");
    } finally {
      isLoading.value = false;
    }
  }
  void fetchFavoriteList() async {
    isLoading.value = true;
    print('hello 1');

    try {
      final response = await client.get(endPoint: ApiService.fetchFavoriteEndpoint);
      print('hello 2');
      print('Response Body-> $response');

      // Extract sessions list
      final favoriteList = response['data']['favorites'] as List<dynamic>;

      if (favoriteList.isNotEmpty) {
        print('hello 3');

        final fetchedFavorites = favoriteList.map<FavoriteResponse>((json) {
          return FavoriteResponse.fromJson(json);
        }).toList();
        print('hello 4');

        fetchedFavoriteList.assignAll(fetchedFavorites);
        print('hello 5');

        print("Fetched ${fetchedFavorites.length} chat sessions");
        print('Fetched Chat session successfully: $chatSessions');
      }

    } catch (e) {
      print("Error fetching chat sessions: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addFavorite()async{
    isLoading.value = true; // Start loading state
    print('location details: ${locationDetails.toJson()}');

    try {
      //Get.toNamed(Routes.REGSUCESS);
      // Send request to API for OTP generation
      print('response data send: ${locationDetails.toJson()}\n\n');
      print('hello1');
      final response = await client.post(
        endPoint: ApiService.addFavoriteEndpoint,
        data: locationDetails.toJson(), // ✅ call instance method
      );
      print('hello2');

      //print('response:: ${response.body}');
      print('response: message: ${response['message']}');

      if (response["message"] !=null) {
        AuthSnackbarUtils.showSuccess(
          response['message'] ?? "added to Saved Locations",
        );
      }
    } catch (e) {
      //print("Password Setup Failed: $e");
      Get.snackbar(
        backgroundColor: AppColors.background,
        "Error",
        "Location save not successful",
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false; // End loading state
    }

  }
  Future<void> removeFavorite(String id)async{
    isLoading.value = true; // Start loading state
    try {
      final response = await client.delete(
        endPoint: '${ApiService.fetchFavoriteEndpoint}$id/',
      );
      print('delete request');

      //print('response:: ${response.body}');
      print('response: message: ${response['message']}');

      if (response["message"] !=null) {

      }
    } catch (e) {
      //print("Password Setup Failed: $e");
      Get.snackbar(
        backgroundColor: AppColors.background,
        "Error",
        "Check your connection",
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false; // End loading state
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

  Future<void> onSelectSession(String sessionId) async {
    chatMessages.clear();
    isLoading.value = true;
    currentSessionId = sessionId;

    try {
      final response = await client.get(
        endPoint: "${ApiService.specificChatSessions}$sessionId",
      );

      print("Response Body-> ${response}");

      // FIX HERE:
      final messages = response['data']?['messages'] as List?;

      if (messages != null && messages.isNotEmpty) {
        final chatList = messages.map(
              (m) => ChatMessageModel(
            content: m['content'] ?? '',
            isUser: m['role'] == 'user',
          ),
        ).toList();

        chatMessages.assignAll(chatList);
        print('✅ Loaded ${chatList.length} old messages');

        WidgetsBinding.instance.addPostFrameCallback((_) {
          scrollToBottom();
        });
      } else {
        print("⚠️ No messages found for session $sessionId");
      }
    } catch (e) {
      print("❌ Error loading session: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // Handle initial prompt from the user
  void handleInitialPrompt(String prompt) {
    textController.text = prompt;
    sendMessage();
  }

  /*void sendMessage() async {
    final messageContent = textController.text.trim();
    if (messageContent.isEmpty) return;

    // 1️⃣ Add user message immediately
    chatMessages.add(ChatMessageModel(content: messageContent, isUser: true));
    textController.clear();

    // Wait for layout before scrolling
    await Future.delayed(const Duration(milliseconds: 50));
    scrollToBottom();

    // 2️⃣ Show "AI typing..."
    final typingMessage = ChatMessageModel(content: '', isUser: false);
    chatMessages.add(typingMessage);

    await Future.delayed(const Duration(milliseconds: 50));
    scrollToBottom();

    try {
      final body = {"message": messageContent, "location": userAddress};
      if (currentSessionId != null) {
        body["session_id"] = currentSessionId!;
      }

      print('sending content: body: ${jsonEncode(body)}');
      final response = await http.post(
        Uri.parse(ApiService.baseUrl + ApiService.chat),
        headers: await setHeader(),
        body: jsonEncode(body),
      );

      print('sending content: x ${response.body}');

      if (response.statusCode == 200) {
        print('hello1');
        final decoded = jsonDecode(response.body);
        print('hello2: $decoded');
        final chatResponse = ChatResponse.fromJson(decoded['data']);
        print('hello3');
        print('receiving content: ${chatResponse}');

        currentSessionId = chatResponse.sessionId;

        // Typing animation with throttled scrolling
        String currentText = '';
        int scrollCounter = 0;

        for (int i = 0; i < chatResponse.response.length; i++) {
          currentText += chatResponse.response[i];

          // Update message
          chatMessages[chatMessages.length-1] = ChatMessageModel.fromChatResponse(
            chatResponse.copyWith(response: currentText),
          );

          // Only scroll every 10 characters or at the end
          scrollCounter++;
          *//*if (scrollCounter % 10 == 0 || i == chatResponse.response.length - 1) {
            scrollToBottom();
          }

          await Future.delayed(const Duration(milliseconds: 1));*//*
        }

        // Final scroll to ensure we're at the bottom
        //await Future.delayed(const Duration(milliseconds: 100));
        //scrollToBottom();

      } else {
        chatMessages[chatMessages.length - 1] = ChatMessageModel(
          content: 'Error: ${response.statusCode}',
          isUser: false,
        );
        scrollToBottom();
      }
    } catch (e) {
      chatMessages[chatMessages.length - 1] = ChatMessageModel(
        content: 'Error sending message',
        isUser: false,
      );
      scrollToBottom();
      print(e);
    }
  }*/

  void sendMessage() async {
    final messageContent = textController.text.trim();
    if (messageContent.isEmpty) return;

    // ✅ Read consent fresh from storage every time (don't rely on cached value)
    final box = GetStorage();
    final freshConsent = box.read('ai_data_consent') ?? false;

    print('📋 DEBUG: isLoggedIn=${isLoggedIn.value}, freshConsent=$freshConsent');

    // ✅ Check AI data consent before sending message
    if (isLoggedIn.value && !freshConsent) {
      print('🚫 DEBUG: Consent is OFF - blocking message');
      Get.snackbar(
        "AI Data Sharing Not Enabled",
        "Please enable AI data sharing in your profile settings to use the chatbot.",
        backgroundColor: AppColors.background,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    print('✅ DEBUG: Consent check passed - proceeding to send message');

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

      print('sending content: body: ${jsonEncode(body)}');
      final response = await http.post(
        Uri.parse(ApiService.baseUrl + ApiService.chat),
        headers: await setHeader(),
        body: jsonEncode(body),
      );
      print('sending content: x ${response.body}');

      if (response.statusCode == 200) {
        print('hello1');
        final decoded = jsonDecode(response.body);
        print('hello2: $decoded');

        final chatResponse = ChatResponse.fromJson(decoded['data']);
        print('hello3');

        print('receiving content: ${chatResponse}');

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


  /*void saveLocationToFavorites(LocationInfo locationInfo) {///todo implement add favorite logic
    favoritesController.addToFavorites(locationInfo);
  }*/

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
    print('sending content:token $token');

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }
}
