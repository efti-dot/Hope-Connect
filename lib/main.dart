// Flutter SDK imports
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Third-party package imports
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';

// Local imports
import 'firebase_options.dart';
import 'app/core/services/in_app_update.dart';
import 'app/core/theme/app_theme.dart';
import 'app/modules/home/hive_database/favorite_location.dart';
import 'app/modules/splash/controllers/splash_controller.dart';
import 'app/routes/app_pages.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialize core services
    await _initializeApp();

    // Run the app
    runApp(const HopeConnectApp());
  } catch (error, stackTrace) {
    debugPrint('❌ App initialization failed: $error');
    debugPrint('Stack trace: $stackTrace');

    // Run minimal error app
    runApp(_buildErrorApp(error.toString()));
  }
}

/// Initialize all required services and configurations
Future<void> _initializeApp() async {
  // Set device orientation preferences
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize local storage
  await GetStorage.init();

  // Initialize Hive database
  await _initializeHive();

  // Initialize Firebase messaging
  await _initializeFirebaseMessaging();

  // Initialize in-app updates
  await _initializeInAppUpdates();
}

/// Initialize Hive database and register adapters
Future<void> _initializeHive() async {
  await Hive.initFlutter();

  // Register adapters
  if (!Hive.isAdapterRegistered(FavoriteLocationAdapter().typeId)) {
    Hive.registerAdapter(FavoriteLocationAdapter());
  }

  debugPrint('✅ Hive database initialized');
}

/// Initialize Firebase messaging with background handler
Future<void> _initializeFirebaseMessaging() async {
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  debugPrint('✅ Firebase messaging initialized');
}

/// Initialize in-app update service
Future<void> _initializeInAppUpdates() async {
  try {
    await InAppUpdateService.initialize();
    debugPrint('✅ In-App Update service initialized');
  } catch (e, stack) {
    debugPrint('⚠️ In-App Update init failed: $e');
    debugPrint('Stack trace: $stack');
  }
}

/// Build error app when initialization fails
Widget _buildErrorApp(String error) {
  return MaterialApp(
    title: 'Hope Connect AI - Error',
    home: Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              'App Initialization Failed',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                error,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Main application widget
class HopeConnectApp extends StatelessWidget {
  const HopeConnectApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          title: "Hope Connect AI",
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.lightTheme,
          initialRoute: AppPages.INITIAL,
          getPages: AppPages.routes,
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
