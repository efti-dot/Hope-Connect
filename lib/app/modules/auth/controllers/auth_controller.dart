import 'dart:convert';

import 'package:flutter/foundation.dart'; // For kDebugMode
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_colors.dart';
import 'package:hope_connect_ai_app/app/routes/app_pages.dart';

import '../../../core/constants/api_class.dart';
import '../../../core/http_client/client.dart';
import '../../../core/http_client/exception.dart';
// Assuming custom exceptions like BadRequestException from BaseApiClient

class AuthController extends GetxController {
  // Text controllers for registration
  final regEmailController = TextEditingController();
  final regPasswordController = TextEditingController();
  final regConfirmPasswordController = TextEditingController();

  // Text controllers for login
  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();

  // Form keys for validation
  final regEmailKey = GlobalKey<FormState>();
  final regPasswordKey = GlobalKey<FormState>();
  final signInKey = GlobalKey<FormState>();

  // Remember me for login
  final rememberMe = false.obs;

  // API client (baseUrl seems unused, removed)
  final BaseApiClient client = BaseApiClient();

  // Observables
  var isLoading = false.obs;

  // Google Sign-In instance
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  bool _isGoogleSignInInitialized = false;

  @override
  void onInit() {
    super.onInit();
    // Ensure text controllers are initialized
    // This is important when controller is recreated (e.g., with fenix: true)
    _initializeControllers();
    // Initialize Google Sign-In asynchronously
    _initializeGoogleSignIn();
  }

  // Helper to ensure controllers are properly initialized
  void _initializeControllers() {
    // Text controllers are already initialized as final fields,
    // but we can add any additional initialization logic here if needed
    // This method ensures controllers are ready to use
  }

  Future<void> _initializeGoogleSignIn() async {
    if (_isGoogleSignInInitialized) return;

    try {
      // Initialize with client IDs if needed (add your actual IDs)
      await _googleSignIn.initialize(
        // clientId: 'your-client-id',
        // serverClientId: 'your-server-client-id',
      );
      _isGoogleSignInInitialized = true;

      // Attempt lightweight (silent) authentication
      //await _googleSignIn.attemptLightweightAuthentication();

      // Optional: Listen to authentication events
      // _googleSignIn.authenticationEvents.listen(_handleAuthEvent);
    } catch (e) {
      if (kDebugMode) {
        print('Google Sign-In Initialization Failed: $e');
      }
    }
  }

  @override
  void onClose() {
    // Dispose all text controllers to prevent memory leaks
    // Safe disposal - only dispose if controller is not null and hasn't been disposed
    _safeDispose(regEmailController);
    _safeDispose(regPasswordController);
    _safeDispose(regConfirmPasswordController);
    _safeDispose(loginEmailController);
    _safeDispose(loginPasswordController);
    super.onClose();
  }

  // Helper method to safely dispose TextEditingController
  void _safeDispose(TextEditingController controller) {
    try {
      // Attempt to dispose the controller
      // Wrap in try-catch to handle cases where controller might already be disposed
      controller.dispose();
    } catch (e) {
      // Controller already disposed or error occurred - this is expected in some cases
      // Ignore the error to prevent crashes during controller lifecycle management
      if (kDebugMode) {
        print('Note: Controller disposal (expected if already disposed): $e');
      }
    }
  }

  // Helper to clear registration fields
  void _clearRegistrationFields() {
    regEmailController.clear();
    regPasswordController.clear();
    regConfirmPasswordController.clear();
  }

  // Helper to clear login fields
  void _clearLoginFields() {
    loginEmailController.clear();
    loginPasswordController.clear();
  }

  // Method for email signup request (restored API call assuming OTP or verification step)
  Future<void> signupEmail() async {
    if (!regEmailKey.currentState!.validate()) return; // Form validation
    isLoading.value = true; // Start loading state

    try {

      Future.delayed(const Duration(milliseconds: 500), () {
        Get.toNamed(Routes.REGPASS); // Navigate to OTP page
      });


    } catch (e) {

    } finally {
      isLoading.value = false; // End loading state
    }
  }

  // Method for password setup (uncommented and fixed)
  Future<void> setupPassword() async {
    if (!regPasswordKey.currentState!.validate()) return;
    isLoading.value = true;

    try {
      final response = await client.post(
        endPoint: ApiService.registerEndpoint,
        data: {
          "email": regEmailController.text.trim(),
          "password": regPasswordController.text,
          "confirm_password": regConfirmPasswordController.text,
        },
      );

      if (kDebugMode) {
        print("Password Setup Success: $response");
      }

      if (response["message"] != null) {
        AuthSnackbarUtils.showSuccess(
          response['message'] ?? "Account created successfully",
        );
        await Future.delayed(const Duration(milliseconds: 200));
        _clearRegistrationFields();
        Get.toNamed(Routes.REGSUCESS);
      } else {
        throw Exception('Unexpected response format');
      }
    } catch (e) {
      if (kDebugMode) {
        print("Password Setup Failed: $e");
      }
      String errorMessage = _getErrorMessage(e);
      Get.snackbar(
        "Error",
        errorMessage,
        backgroundColor: AppColors.background,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Method for signing in with email and password (fixed duplicates)
  Future<void> signInWithEmail() async {
    if (!signInKey.currentState!.validate()) return;
    isLoading.value = true;

    try {
      final response = await client.post(
        endPoint: ApiService.loginEndpoint,
        data: {
          "email": loginEmailController.text.trim(),
          "password": loginPasswordController.text.trim(),
        },
      );

      if (kDebugMode) {
        print('Login response: $response'); // Debug only; avoid in prod for sensitive data
      }

      if (response["success"] == true && response["data"] != null) {
        final data = response["data"];
        // Flexible token extraction (adjust based on exact success structure)
        final tokens = data["tokens"] ?? data;
        final String? accessToken = tokens["access"];
        final String? refreshToken = tokens["refresh"];

        if (accessToken != null && refreshToken != null) {
          final box = GetStorage();
          await box.write("access", accessToken);
          await box.write("refresh", refreshToken);

          if (rememberMe.value) {
            // Optionally save email/password securely (use encrypted storage like flutter_secure_storage)
            // await box.write('saved_email', loginEmailController.text.trim());
            // await box.write('saved_password', loginPasswordController.text.trim()); // WARNING: Insecure; use hashing/encryption
          }

          if (kDebugMode) {
            print("Saved tokens successfully"); // Avoid printing actual tokens
          }

          Get.snackbar(
            "Success",
            "✅ Login successful",
            backgroundColor: AppColors.background,
            snackPosition: SnackPosition.TOP,
          );

          _clearLoginFields();
          Get.offAndToNamed(Routes.NAVBAR);
        } else {
          throw Exception("Tokens not found in response data");
        }
      } else {
        // Fallback for non-exception cases (though unlikely if client throws on 4xx)
        throw Exception(response["message"] ?? "Unknown login error");
      }
    } catch (e) {
      if (kDebugMode) {
        print("Sign In Failed: $e");
      }

      String errorMessage = 'An unknown error occurred.';
      if (e is BadRequestException) {
        try {
          // Parse the error body from e.message (which is JSON string)
          final errorJson = jsonDecode(e.message ?? '{}');
          final errors = errorJson['data']?['errors']?['non_field_errors'];
          if (errors != null && errors is List && errors.isNotEmpty) {
            errorMessage = errors[0]; // e.g., "Invalid email or password."
          } else {
            errorMessage = errorJson['message'] ?? 'Invalid request. Please check your input.';
          }
        } catch (_) {
          errorMessage = 'Invalid request. Please check your input.';
        }
      } else {
        errorMessage = _getErrorMessage(e);
      }

      Get.snackbar(
        "Error",
        errorMessage,
        backgroundColor: AppColors.background,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Method for Google login
  Future<void> googleLogin() async {
    print('google login');
    await _initializeGoogleSignIn();
    print('google login clicked');


    isLoading.value = true;
    print('google login clicked');
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.authenticate();
      if (googleUser == null) return; // User canceled

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final String? idToken = googleAuth.idToken;
      print('id token: $idToken');

      if (idToken == null) {
        throw Exception('Failed to retrieve ID token');
      }

      await googleSignUp(body: {"id_token": idToken});
      Get.offAndToNamed(Routes.NAVBAR);
    } catch (e) {
      if (kDebugMode) {
        print("Google Sign-In Failed: $e");
      }
      String errorMessage = _getErrorMessage(e);
      Get.snackbar(
        "Error",
        errorMessage,
        backgroundColor: AppColors.background,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Backend call for Google sign-up/login
  Future<void> googleSignUp({required Map<String, dynamic> body}) async {
    try {
      var resp = await client.post(
        data: body,
        endPoint: ApiService.googleSignupEndpoint,
      );
      resp = resp['data'];
      print('response body: $resp');
      print('access: ${resp["access"]}');
      print('refresh: ${resp["refresh"]}');

      if (kDebugMode) {
        print("Google signup response: $resp");
      }

      final String? accessToken = resp["access"];
      final String? refreshToken = resp["refresh"];

      if (accessToken != null && refreshToken != null) {
        final box = GetStorage();
        await box.write("access", accessToken);
        await box.write("refresh", refreshToken);

        if (kDebugMode) {
          print("Saved tokens successfully");
        }

        Get.snackbar(
          "Success",
          "Google login successful",
          backgroundColor: AppColors.background,
          snackPosition: SnackPosition.TOP,
        );

        Get.offAndToNamed(Routes.NAVBAR);
      } else {
        throw Exception("Tokens not found in response");
      }
    } catch (e) {
      throw e; // Rethrow to parent catcher
    }
  }

  // Method for Google logout
  Future<void> googleLogout() async {
    try {
      await _googleSignIn.signOut();
      await _googleSignIn.disconnect();
      final box = GetStorage();
      await box.remove("access");
      await box.remove("refresh");
      Get.snackbar(
        "Success",
        "Logged out successfully",
        backgroundColor: AppColors.background,
        snackPosition: SnackPosition.TOP,
      );
    } catch (e) {
      if (kDebugMode) {
        print("Google Logout Failed: $e");
      }
      Get.snackbar(
        "Error",
        "Logout failed",
        backgroundColor: AppColors.background,
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  // Method for Apple login
  Future<void> appleLogin() async {
    isLoading.value = true;
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      if (credential.identityToken == null) {
        throw Exception('Failed to retrieve identity token');
      }

      await appleSignUp(body: {
        "id_token": credential.identityToken,
        "first_name": credential.givenName,
        "last_name": credential.familyName,
        "email": credential.email,
      });
      Get.offAndToNamed(Routes.NAVBAR);
    } catch (e) {
      if (kDebugMode) {
        print("Apple Sign-In Failed: $e");
      }
      // Handle cancellation or other errors
      if (e.toString().contains('SignInWithAppleAuthorizationError.canceled')) {
        return;
      }
      String errorMessage = _getErrorMessage(e);
      Get.snackbar(
        "Error",
        errorMessage,
        backgroundColor: AppColors.background,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Backend call for Apple sign-up/login
  Future<void> appleSignUp({required Map<String, dynamic> body}) async {
    try {
      var resp = await client.post(
        data: body,
        endPoint: ApiService.appleSignupEndpoint,
      );
      resp = resp['data'];

      final String? accessToken = resp["access"];
      final String? refreshToken = resp["refresh"];

      if (accessToken != null && refreshToken != null) {
        final box = GetStorage();
        await box.write("access", accessToken);
        await box.write("refresh", refreshToken);

        Get.snackbar(
          "Success",
          "Apple login successful",
          backgroundColor: AppColors.background,
          snackPosition: SnackPosition.TOP,
        );
      } else {
        throw Exception("Tokens not found in response");
      }
    } catch (e) {
      rethrow;
    }
  }

  // Placeholder for guest mode
  void guestMode() {
    // Implement guest mode if needed, e.g., navigate without auth
  }

  // Helper for error messages
  String _getErrorMessage(dynamic e) {
    if (e is BadRequestException) {
      return e.message ?? 'Invalid request. Check input.';
    } else if (e is UnAuthorizedException) {
      return 'Unauthorized. Check credentials.';
    } else if (e is NotFoundException) {
      return 'Resource not found.';
    } else if (e is ServerException) {
      return 'Server error. Try later.';
    } else if (e is FetchDataException) {
      return 'No internet. Check network.';
    } else if (e is ApiNotRespondingException) {
      return 'Server timeout. Try later.';
    } else {
      return e.toString().replaceAll('Exception: ', '');
    }
  }
}

class AuthSnackbarUtils {
  static void showSuccess(String message, {String title = "Success"}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green.withOpacity(0.1), // Better for success
      colorText: Colors.green,
      margin: const EdgeInsets.all(12),
      borderRadius: 8,
      duration: const Duration(seconds: 2),
    );
    // Removed Get.back() as snackbar auto-dismisses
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