import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_colors.dart';
import 'package:hope_connect_ai_app/app/routes/app_pages.dart';

import '../../../core/constants/api_class.dart';
import '../../../core/http_client/client.dart';

class AuthController extends GetxController {
  final regEmailController = TextEditingController();
  final regPasswordController = TextEditingController();
  final regConfirmPasswordController = TextEditingController();
  final rememberMe = false.obs;

  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();

  final regEmailKey = GlobalKey<FormState>();
  final regPasswordKey = GlobalKey<FormState>();
  final signInKey = GlobalKey<FormState>();

  final BaseApiClient client = BaseApiClient();
  final ApiService baseUrl = ApiService();
  var isLoading = false.obs;

  var otpValue = '';
  final Rx<GoogleSignInAccount?> currentUser = Rx<GoogleSignInAccount?>(null);

  @override
  void onClose() {
    // Dispose the controllers when the controller is disposed
    /*regEmailController.dispose();
    regPasswordController.dispose();
    regConfirmPasswordController.dispose();*/
    super.onClose();
  }

  @override
  void onInit() {
    super.onInit();
  }

  // Method for email signup request
  Future<void> signupEmail() async {
    if (!regEmailKey.currentState!.validate()) return; // Form validation
    isLoading.value = true; // Start loading state

    try {

      Future.delayed(const Duration(milliseconds: 500), () {
        Get.toNamed(Routes.REGPASS); // Navigate to OTP page
      });

      // Send request to API for OTP generation
      /*final response = await client.post(///todo uncomment and use this pare
        endPoint: ApiService.registerOtpRequest,
        data: {"email": regEmailController.text.trim()},
      );

      print("Signup Success: $response");

      if (response["message"] != null) {
        AuthSnackbarUtils.showSuccess(
          response['message'] ?? "Verify the OTP sent to your email",
        );
        Future.delayed(const Duration(milliseconds: 200), () {
          Get.toNamed(Routes.REGPASS); // Navigate to OTP page
        });
      }*/
    } catch (e) {
      print("Signup Failed: $e");
      Get.snackbar(
          backgroundColor: AppColors.background,
        "Error",
        'Check your email',
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false; // End loading state
    }
  }

  // Method for submit otp request
  Future<void> submitOtp() async {
    if (otpValue.length != 4) return; // Form validation
    isLoading.value = true; // Start loading state

    try {
      // Send request to API for OTP generation
      final response = await client.post(
        endPoint: ApiService.registerOtpVerify,
        data: {"email": regEmailController.text, "otp": otpValue},
      );
      print('response: ${response}');

      if (response["message"] != null) {
        AuthSnackbarUtils.showSuccess(
          response['message'] ?? "Otp Verification Successful",
        );
        print('if is calling');
        Future.delayed(const Duration(milliseconds: 200), () {
          Get.toNamed(Routes.REGPASS); // Navigate to OTP page
        });
      }
    } catch (e) {
      //print("Signup Failed: $e");
      print('calling exception');
      Get.snackbar(
          backgroundColor: AppColors.background,
        "Error",
        'Invalid or expired OTP',
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false; // End loading state
    }
  }

  // Method for password signup request
  Future<void> setupPassword() async {
    if (!regPasswordKey.currentState!.validate()) return; // Form validation
    isLoading.value = true; // Start loading state

    try {

      Get.toNamed(Routes.REGSUCESS);
      // Send request to API for OTP generation
      /*final response = await client.post(///todo uncomment this logic
        endPoint: ApiService.registerSetPassword,
        data: {
          "email": regEmailController.text.trim(),
          "password": regPasswordController.text,
          "confirm_password": regConfirmPasswordController.text,
        },
      );

      print("Signup Success: $response");

      if (response["message"] != null) {
        *//*AuthSnackbarUtils.showSuccess(
          response['message'] ?? "Verify the OTP sent to your email",
        );*//*
        Future.delayed(const Duration(milliseconds: 200), () {
          Get.toNamed(Routes.REGSUCESS);
        });
      }*/
    } catch (e) {
      print("Password Setup Failed: $e");
      Get.snackbar(
          backgroundColor: AppColors.background,
        "Error",
        "Password Couldn't setup",
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false; // End loading state
    }
  }

  // Method for email signup request
  Future<void> signInWithEmail() async {
    Get.offAndToNamed(Routes.NAVBAR);
    // Get.toNamed(Routes.HOME);
    if (!signInKey.currentState!.validate()) return; // Form validation
    isLoading.value = true; // Start loading state
    try {
      // Send request to API for OTP generation
      final response = await client.post(
        endPoint: ApiService.loginEndpoint,
        data: {
          "email": loginEmailController.text.trim(),
          "password": loginPasswordController.text.trim(),
        },
      );

      // Check if the response is successful
      if (response["success"] == true && response["data"] != null) {
        final box = GetStorage();
        final data = response["data"]; // Get the nested 'data' map
        print('the response is sucess');

        // Access tokens from the 'data' map
        final String? accessToken = data["access"];
        final String? refreshToken = data["refresh"];

        if (accessToken != null && refreshToken != null) {
          // Save tokens in local storage
          await box.write("access", accessToken);
          await box.write("refresh", refreshToken);

          print("Saved token: ${box.read('access')} && ${box.read('refresh')}");

          // Show success message
          Get.snackbar(
          backgroundColor: AppColors.background,
            "Success",
            "✅ Login successful",
            snackPosition: SnackPosition.TOP,
          );

          // Navigate to the home page
          Get.offAndToNamed(Routes.NAVBAR);
          // Get.offAndToNamed(Routes.BOTTOM_NAVBAR);
        } else {
          // Handle case where tokens are missing from the 'data' map
          print("Login Failed: Tokens not found in response data.");
          Get.snackbar(
          backgroundColor: AppColors.background,
            "Error",
            "Authentication failed. Tokens not provided.",
            snackPosition: SnackPosition.TOP,
          );
        }
      } else {
        // Handle cases where login status is not 'success'
        final String message = response["message"] ?? "Unknown login error.";
        print("Login Failed: $message");
        Get.snackbar(
          backgroundColor: AppColors.background,
          "Error",
          "Login not successful",
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      print("Sign In Failed: $e");
      Get.snackbar(
        backgroundColor: AppColors.background,
        "Error",
        'Login not sucessfull',
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false; // End loading state
    }
  }

  Future<void> googleLogin() async {
    try {
      await GoogleSignIn.instance.authenticate();
    } catch (e) {
      // Get.snackbar("Error", "Google Sign-In failed: $e");
      final GoogleSignIn signIn = GoogleSignIn.instance;

      // Initialize Google Sign-In
      signIn.initialize().then((_) {
        signIn.authenticationEvents.listen((event) async {
          switch (event) {
            case GoogleSignInAuthenticationEventSignIn():
              currentUser.value = event.user;
              final auth = await event.user.authentication;

              // Send login body to backend
              await googleSignUp(body: {"id_token": auth.idToken ?? ""});

            case GoogleSignInAuthenticationEventSignOut():
              currentUser.value = null;
          }
        });

        // Attempt auto-login
        signIn.attemptLightweightAuthentication();
      });
    }
  }

  /// 🔹 Call backend with Google token
  Future<void> googleSignUp({required Map<String, dynamic> body}) async {
    try {
      isLoading.value = true;
      final resp = await client.post(
        data: body,
        endPoint: ApiService.googleSignupEndpoint,
      );

      print("Google signup response: $resp");
      final String? accessToken = resp["access"];
      final String? refreshToken = resp["refresh"];

      final box = GetStorage();
      await box.write("access", accessToken);
      await box.write("refresh", refreshToken);

      print("Saved token: ${box.read('access')} && ${box.read('refresh')}");
      Get.snackbar(
          backgroundColor: AppColors.background,"Success", "Google login successful");
      // Navigate or save tokens here
      Get.offAndToNamed(Routes.NAVBAR);
    } catch (e) {
      // Get.snackbar("Error", "Something went wrong: ");
      print("Google Sign-Up Failed: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> googleLogout() async {
    await GoogleSignIn.instance.disconnect();
    currentUser.value = null;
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
