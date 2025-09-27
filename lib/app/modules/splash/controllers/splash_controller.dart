import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../../../routes/app_pages.dart';
import '../../notification/controllers/notification_controller.dart';

class SplashController extends GetxController {
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() async {
    super.onReady();

    // Now, all the asynchronous logic lives here
    final box = GetStorage();
    final token = box.read('access');
    final firstTime = box.read('isFirstTime');

    final loggedIn = token != null;
    final isFirstTime = firstTime == null; // isFirstTime should be true if it's null
    print("token is: $token");

    // Now, perform the navigation
    await Future.delayed(Duration(seconds: 2));
    await messaging.requestPermission();

    String? token_firebase = await messaging.getToken();
    final response = await http.post(
      Uri.parse(
        "https://c19bc023edf7.ngrok-free.app/api/accounts/firebase-token/",
      ),
      headers: {"Authorization": "Bearer $token"},
      body: {"firebase_token": token_firebase},
    );

    // Print response
    print("Status code: ${response.statusCode}");
    print("Body: ${response.body}");

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("Notification received: ${message.notification?.title}");
      // Optionally, refresh your notification list
      final controller = Get.find<NotificationController>();
      controller.fetchNotifications();
    });

    if (loggedIn) {
      Get.offAllNamed(Routes.NAVBAR);
    } else {
      if (isFirstTime) {
        box.write('isFirstTime', false); // Set 'isFirstTime' to false after first time
        Get.offAllNamed(Routes.ONBOARDING);
      } else {
        Get.offAllNamed(Routes.AUTH);
      }
    }
  }

  // ⭐️ This is no longer async, as it only performs a synchronous read.
  bool loggedIN() {
    final box = GetStorage();
    final token = box.read('access');
    print("token is: $token");
    return token != null;
  }
}
