import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hope_connect_ai_app/app/routes/app_pages.dart';
import '../../../core/constants/api_class.dart';
import '../../../core/http_client/client.dart';

class AuthController extends GetxController {
  final regEmailController = TextEditingController();
  final regPasswordController = TextEditingController();
  final regConfirmPasswordController = TextEditingController();

  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();

  final regEmailKey = GlobalKey<FormState>();
  final regPasswordKey = GlobalKey<FormState>();
  final signInKey = GlobalKey<FormState>();

  final BaseApiClient client = BaseApiClient();
  final ApiService baseUrl = ApiService();
  var isLoading = false.obs;

  var otpValue = '';

  // Method for email signup request
  Future<void> signupEmail() async {
    if (!regEmailKey.currentState!.validate()) return;  // Form validation
    isLoading.value = true;  // Start loading state

    try {
      // Send request to API for OTP generation
      final response = await client.post(
        endPoint: ApiService.registerOtpRequest,
        data: {
          "email": regEmailController.text.trim(),
        },
      );

      print("Signup Success: $response");

      if (response["message"] != null) {
        AuthSnackbarUtils.showSuccess(
          response['message'] ?? "Verify the OTP sent to your email",
        );
        Future.delayed(const Duration(milliseconds: 200), () {
          Get.toNamed(Routes.REGOTP);  // Navigate to OTP page
        });
      }
    } catch (e) {
      print("Signup Failed: $e");
      Get.snackbar("Error", e.toString(), snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false;  // End loading state
    }
  }

  // Method for submit otp request
  Future<void> submitOtp() async {
    if (otpValue.length!=4) return;  // Form validation
    isLoading.value = true;  // Start loading state

    try {
      // Send request to API for OTP generation
      final response = await client.post(
        endPoint: ApiService.registerOtpVerify,
        data: {
          "email": regEmailController.text,
          "otp": otpValue,
        },
      );
      print('response: ${response}');

      if (response["message"] != null) {
        AuthSnackbarUtils.showSuccess(
          response['message'] ?? "Otp Verification Successful",
        );
        print('if is calling');
        Future.delayed(const Duration(milliseconds: 200), () {
          Get.toNamed(Routes.REGPASS);  // Navigate to OTP page
        });
      }
    } catch (e) {
      //print("Signup Failed: $e");
      print('calling exception');
      Get.snackbar("Error", 'Invalid or expired OTP', snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false;  // End loading state
    }
  }

  // Method for password signup request
  Future<void> setupPassword() async {
    if (!regPasswordKey.currentState!.validate()) return;  // Form validation
    isLoading.value = true;  // Start loading state

    try {
      // Send request to API for OTP generation
      final response = await client.post(
        endPoint: ApiService.registerOtpRequest,
        data: {
          "email": regEmailController.text.trim(),
          "password": regPasswordController.text,
          "confirm_password": regConfirmPasswordController.text,
        },
      );

      print("Signup Success: $response");

      if (response["message"] != null) {
        /*AuthSnackbarUtils.showSuccess(
          response['message'] ?? "Verify the OTP sent to your email",
        );*/
        Future.delayed(const Duration(milliseconds: 200), () {
          Get.toNamed(Routes.REGSUCESS);
        });
      }
    } catch (e) {
      print("Password Setup Failed: $e");
      Get.snackbar("Error", "Password Couldn't setup", snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false;  // End loading state
    }
  }

  // Method for email signup request
  Future<void> signInWithEmail() async {
    Get.toNamed(Routes.HOME);
    if (!signInKey.currentState!.validate()) return;  // Form validation
    isLoading.value = true;  // Start loading state
    try {
      // Send request to API for OTP generation
      final response = await client.post(
        endPoint: ApiService.loginEndpoint,
        data: {
          "email": loginEmailController.text.trim(),
          "password": loginPasswordController.text.trim(),
        },
      );
      print("Signin Success: $response");

      if (response["message"] != null) {
        AuthSnackbarUtils.showSuccess(
          response['message'] ?? "Sign In Failed",
        );
        Future.delayed(const Duration(milliseconds: 200), () {
          Get.toNamed(Routes.HOME);  // Navigate to OTP page
        });
      }
    } catch (e) {
      print("Sign In Failed: $e");
      Get.snackbar("Error", e.toString(), snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false;  // End loading state
    }
  }

  // Placeholder for guest mode functionality (if needed)
  void guestMode() {
    // Implement guest mode functionality if needed
  }
}

class AuthSnackbarUtils {
  static void showSuccess(String message, {String title = "Success"}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.white.withOpacity(0.1),
      colorText: Colors.black,
      margin: const EdgeInsets.all(12),
      borderRadius: 8,
      duration: const Duration(milliseconds: 1600),
    );
    Future.delayed(const Duration(milliseconds: 2100), () {
      Get.back();
    });
  }

  static void showError(String message, {String title = "Error"}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red.withOpacity(0.1),
      colorText: Colors.red,
      margin: const EdgeInsets.all(12),
      borderRadius: 8,
      duration: const Duration(seconds: 2),
    );
  }
}
