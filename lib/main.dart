import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http show post;

import 'app/modules/notification/controllers/notification_controller.dart';
import 'app/routes/app_pages.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await GetStorage.init();
  final box = GetStorage();
  final token = box.read('access');

  bool loggedIN() {
    print("token is: $token");
    return token != null;
  }

  FirebaseMessaging messaging = FirebaseMessaging.instance;

  // Request permissions
  await messaging.requestPermission();

  // Get token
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

  runApp(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          title: "Application",
          initialRoute: loggedIN() ? AppPages.HOMEPAGE : AppPages.INITIAL,
          getPages: AppPages.routes,
          debugShowCheckedModeBanner: false,
        );
      },
    ),
  );
}
