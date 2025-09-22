import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hope_connect_ai_app/app/routes/app_pages.dart';

import '../../../core/constants/api_class.dart';
import '../../../core/http_client/client.dart';

class AuthController extends GetxController {
  final regEmailController = TextEditingController();
  final regOtpController = TextEditingController();
  final regPasswordController = TextEditingController();
  final regConfirmPasswordController = TextEditingController();

  final regEmailKey = GlobalKey<FormState>();
  final regOtpKey = GlobalKey<FormState>();
  final regPasswordKey = GlobalKey<FormState>();

  final BaseApiClient client = BaseApiClient();
  final ApiService baseUrl = ApiService();
  var isLoading = false.obs;


  Future<void> signupEmail() async {
    if (!regEmailKey.currentState!.validate()) return;
    //7954
    isLoading.value = true;
    try {
      final response = await client.post(
        endPoint: ApiService.registerOtpRequest,
        data: {
          "email": regEmailController.text.trim(),
        },
      );

      print("Login Success: $response");

      if (response["message"] != null) {
        AuthSnackbarUtils.showSuccess(
          response['message'] ?? "Verify the otp send to your email",
        );
        Future.delayed(const Duration(milliseconds: 500), () {
          Get.toNamed(Routes.REGOTP);
        });
      }
    } catch (e) {
      print("Login Failed: $e");
      Get.snackbar("Error", e.toString(), snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false;
    }
  }

  void guestMode() {
    //Get.offAndToNamed(Routes.SEARCH_PARCEL);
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
