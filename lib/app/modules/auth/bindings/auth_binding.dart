import 'package:get/get.dart';

import '../controllers/auth_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    // Ensure AuthController is available during auth navigation
    // This prevents "used after disposal" errors when navigating between auth pages
    
    // Try to reuse existing controller if it's still valid
    if (Get.isRegistered<AuthController>()) {
      try {
        // Verify controller is accessible (not disposed)
        Get.find<AuthController>();
        // Controller is valid - reuse it
        return;
      } catch (e) {
        // Controller was disposed - remove stale registration
        try {
          Get.delete<AuthController>(force: true);
        } catch (_) {
          // Ignore cleanup errors
        }
      }
    }
    
    // Register controller with fenix: true
    // fenix allows automatic recreation if controller is disposed during navigation
    // This is essential when using Get.offAllNamed which removes all routes
    Get.lazyPut<AuthController>(
      () => AuthController(),
      fenix: true, // Recreate if disposed - key feature to prevent "used after disposal" errors
    );
  }
}
