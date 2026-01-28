import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;
import 'dart:io' show Platform;

import '../../../core/constants/api_class.dart';
import '../../../routes/app_pages.dart';
import '../../home/hive_database/favorite_location.dart';
import '../../notification/controllers/notification_controller.dart';
import '../../../core/services/in_app_update.dart';

// 🌙 Background message handler (must be top-level)
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("🔔 Background message received: ${message.messageId}");
  print("Title: ${message.notification?.title}");
  print("Body: ${message.notification?.body}");
}

// 🪄 Notification plugin instance
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

class SplashController extends GetxController {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  // Observable for update info
  Rx<UpdateInfo?> updateInfo = Rx<UpdateInfo?>(null);
  RxBool isCheckingUpdate = false.obs;
  RxBool showUpdateDialog = false.obs;
  
  // Track initialization state
  RxBool isInitializing = true.obs;

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() async {
    super.onReady();
    
    // Start initialization
    isInitializing.value = true;

    // Initialize critical services sequentially
    await _initializeServices();
    
    // Allow at least 2 seconds of splash screen
    await Future.delayed(const Duration(seconds: 2));
    
    isInitializing.value = false;

    final box = GetStorage();
    final token = box.read('access');
    final firstTime = box.read('isFirstTime');
    final loggedIn = token != null;
    final isFirstTime = firstTime == null;

    print("🧠 First time: $firstTime");
    print("🔐 Access token: $token");

    // Check for updates
    await checkForUpdates();

    // If no update or user dismissed optional update, continue with app flow
    if (updateInfo.value == null ||
        (!updateInfo.value!.isUpdateRequired && !showUpdateDialog.value)) {
      await _continueAppFlow(loggedIn, isFirstTime, token);
    }
  }

  /// Initialize all required services that were removed from main.dart
  Future<void> _initializeServices() async {
    try {
      debugPrint('🚀 [SPLASH CONTROLLER] Starting service initialization...');

      // 1. Initialize Hive
      await _initializeHive();

      // 2. Initialize In-App Updates
      await _initializeInAppUpdates();

      debugPrint('✅ [SPLASH CONTROLLER] Service initialization complete');
    } catch (e, stack) {
      debugPrint('❌ [SPLASH CONTROLLER] Service initialization failed: $e');
      debugPrintStack(stackTrace: stack);
      // We continue anyway, as some failures might be recoverable or non-critical
    }
  }

  /// Initialize Hive database and register adapters
  Future<void> _initializeHive() async {
    try {
      await Hive.initFlutter();

      // Register adapters
      if (!Hive.isAdapterRegistered(FavoriteLocationAdapter().typeId)) {
        Hive.registerAdapter(FavoriteLocationAdapter());
      }

      debugPrint('✅ [SPLASH CONTROLLER] Hive database initialized');
    } catch (e) {
      debugPrint('⚠️ [SPLASH CONTROLLER] Hive init failed: $e');
    }
  }

  /// Initialize in-app update service
  Future<void> _initializeInAppUpdates() async {
    try {
      await InAppUpdateService.initialize();
      debugPrint('✅ [SPLASH CONTROLLER] In-App Update service initialized');
    } catch (e) {
      debugPrint('⚠️ [SPLASH CONTROLLER] In-App Update init failed: $e');
    }
  }

  /// Check for app updates
  Future<void> checkForUpdates() async {
    try {
      debugPrint('🔄 [SPLASH CONTROLLER] Starting update check');
      isCheckingUpdate.value = true;

      final info = await InAppUpdateService.checkForUpdates();

      debugPrint('''
📊 [SPLASH CONTROLLER] Update Info Received:
   • currentVersion: ${info.currentVersion}
   • latestVersion: ${info.latestVersion}
   • minimumRequiredVersion: ${info.minimumRequiredVersion}
   • isUpdateAvailable: ${info.isUpdateAvailable}
   • isUpdateRequired: ${info.isUpdateRequired}
   • updateType: ${info.updateType}
      ''');

      updateInfo.value = info;

      if (info.isUpdateRequired) {
        debugPrint('🔴 [SPLASH CONTROLLER] FORCE UPDATE REQUIRED');
        showUpdateDialog.value = true;
      } else if (info.isUpdateAvailable) {
        debugPrint('🟡 [SPLASH CONTROLLER] OPTIONAL UPDATE AVAILABLE');
        showUpdateDialog.value = true;
      } else {
        debugPrint('✅ [SPLASH CONTROLLER] APP IS UP TO DATE');
        showUpdateDialog.value = false;
      }
    } catch (e, stack) {
      debugPrint('❌ [SPLASH CONTROLLER] Error checking updates: $e');
      debugPrintStack(stackTrace: stack);
      updateInfo.value = null;
      showUpdateDialog.value = false;
    } finally {
      isCheckingUpdate.value = false;
    }
  }

  /// Continue with normal app flow (FCM setup + navigation)
  Future<void> _continueAppFlow(bool loggedIn, bool isFirstTime, String? token) async {
    // Request FCM permissions
    await messaging.requestPermission();

    // 🔥 Initialize notification plugin
    await _initLocalNotifications();

    // 🔥 Register background handler
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // 🔥 Get Firebase token (with iOS fix)
    String? tokenFirebase = await _getFirebaseToken();
    print("📱 Firebase Token: $tokenFirebase");

    // Send to backend if logged in
    if (token != null && tokenFirebase != null) {
      final response = await http.post(
        Uri.parse(
          "${ApiService.baseUrl}/api/notifications/devices/register/",
        ),
        headers: {"Authorization": "Bearer $token"},
        body: {"token": tokenFirebase},
      );
      print("📡 Token send status: ${response.statusCode}");
      print("Response: ${response.body}");
    }

    // Setup all message listeners
    setupInteractedMessage();

    // 🌍 Navigation logic
    final box = GetStorage();
    if (loggedIn) {
      Get.offAllNamed(Routes.NAVBAR);
    } else {
      if (isFirstTime) {
        box.write('isFirstTime', false);
        Get.offAllNamed(Routes.ONBOARDING);
      } else {
        Get.offAllNamed(Routes.AUTH);
      }
    }
  }

  /// Get Firebase token with iOS APNs token handling
  Future<String?> _getFirebaseToken() async {
    try {
      // For iOS, wait for APNs token to be available
      if (Platform.isIOS) {
        print("🍎 iOS detected - checking APNs token...");

        // Wait for APNs token with timeout
        String? apnsToken;
        int attempts = 0;
        const maxAttempts = 10;

        while (apnsToken == null && attempts < maxAttempts) {
          try {
            apnsToken = await messaging.getAPNSToken();
            if (apnsToken != null) {
              print("✅ APNs token obtained: $apnsToken");
              break;
            }
          } catch (e) {
            print("⏳ Waiting for APNs token... (attempt ${attempts + 1}/$maxAttempts)");
          }

          await Future.delayed(const Duration(milliseconds: 500));
          attempts++;
        }

        if (apnsToken == null) {
          print("⚠️ APNs token not available after $maxAttempts attempts");
          return null;
        }
      }

      // Get FCM token
      final fcmToken = await messaging.getToken();
      print("✅ FCM token obtained: $fcmToken");
      return fcmToken;

    } catch (e) {
      print("❌ Error getting Firebase token: $e");
      return null;
    }
  }

  /// Handle "Update Later" action
  void onUpdateLater() {
    debugPrint('⏭️ [SPLASH CONTROLLER] User chose update later');
    showUpdateDialog.value = false;

    final box = GetStorage();
    final token = box.read('access');
    final firstTime = box.read('isFirstTime');
    final loggedIn = token != null;
    final isFirstTime = firstTime == null;

    _continueAppFlow(loggedIn, isFirstTime, token);
  }

  // ✅ Foreground / Background / Terminated setup
  void setupInteractedMessage() async {
    // 1️⃣ App opened from terminated state
    RemoteMessage? initialMessage =
    await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _handleMessage(initialMessage);
    }

    // 2️⃣ App in background, user taps notification
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessage);

    // 3️⃣ App in foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("🔔 Foreground message: ${message.notification?.title}");
      final controller = Get.find<NotificationController>();
      controller.fetchNotifications();

      // Show as local notification
      _showLocalNotification(message);
    });
  }

  // ✅ Handle message tap navigation
  void _handleMessage(RemoteMessage message) {
    print("📩 Notification tapped: ${message.notification?.title}");
    final data = message.data;

    if (data['type'] == 'chat') {
      Get.toNamed('/chat', arguments: data);
    } else if (data['type'] == 'alert') {
      Get.toNamed('/alerts');
    } else {
      Get.toNamed('/notifications');
    }
  }

  // ✅ Initialize local notifications
  Future<void> _initLocalNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    // 👇 REQUIRED FOR iOS
    const DarwinInitializationSettings initializationSettingsIOS =
    DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
    InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        print("User tapped local notification: ${response.payload}");
      },
    );
  }

  // ✅ Show notification when app is in foreground
  Future<void> _showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'default_channel',
      'General Notifications',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      ticker: 'ticker',
    );

    // 👇 Add iOS notification details
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await flutterLocalNotificationsPlugin.show(
      message.hashCode,
      message.notification?.title ?? 'New Notification',
      message.notification?.body ?? '',
      platformDetails,
      payload: message.data.toString(),
    );
  }

  // ✅ Simple logged-in check
  bool loggedIN() {
    final box = GetStorage();
    final token = box.read('access');
    print("token is: $token");
    return token != null;
  }
}