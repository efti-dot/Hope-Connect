import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/api_class.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/http_client/client.dart';
import '../../../routes/app_pages.dart';
import '../../auth/controllers/auth_controller.dart';

class ForgotPassController extends GetxController {

  final passResetEmailController = TextEditingController();
  final passResetPasswordController = TextEditingController();
  final passResetConfirmPasswordController = TextEditingController();

  final passResetEmailKey = GlobalKey<FormState>();
  final passResetPasswordKey = GlobalKey<FormState>();

  final BaseApiClient client = BaseApiClient();
  final ApiService baseUrl = ApiService();
  var isLoading = false.obs;

  var otpValue = '';

  @override
  void onClose() {
    // Dispose the controllers when the controller is disposed
    passResetEmailController.dispose();
    passResetPasswordController.dispose();
    passResetConfirmPasswordController.dispose();
    super.onClose();
  }

  // Method for email signup request
  Future<void> passResetEmailConfirm() async {
    Get.toNamed(Routes.PASSRESET_OTP);
    /*if (!passResetEmailKey.currentState!.validate()) return;  // Form validation
    isLoading.value = true;  // Start loading state

    try {
      // Send request to API for OTP generation
      final response = await client.post(
        endPoint: ApiService.forgotPassOtpRequest,
        data: {
          "email": passResetEmailController.text.trim(),
        },
      );

      print("Signup Success: $response");

      if (response["message"] != null) {
        AuthSnackbarUtils.showSuccess(
          response['message'] ?? "Verify the OTP sent to your email",
        );
        Future.delayed(const Duration(milliseconds: 200), () {
          print('navigating to page pass reset otp');
          Get.toNamed(Routes.PASSRESET_OTP);  // Navigate to OTP page
        });
      }
    } catch (e) {

      Get.snackbar(
          backgroundColor: AppColors.background,"Error", e.toString(), snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false;  // End loading state
    }*/
  }

  // Method for submit otp request
  Future<void> passResetOtpConfirm() async {
    Get.toNamed(Routes.PASSRESET_PASSWORD);  // Navigate to OTP page
    /*if (otpValue.length!=4) return;  // Form validation
    isLoading.value = true;  // Start loading state

    try {
      // Send request to API for OTP generation
      final response = await client.post(
        endPoint: ApiService.forgotPassOtpVerify,
        data: {
          "email": passResetEmailController.text,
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
          Get.toNamed(Routes.PASSRESET_PASSWORD);  // Navigate to OTP page
        });
      }
    } catch (e) {
      Get.snackbar(
          backgroundColor: AppColors.background,"Error", 'Invalid or expired OTP', snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false;  // End loading state
    }*/
  }

  // Method for password signup request
  Future<void> passResetPasswordSetup() async {
    Get.toNamed(Routes.PASS_RESET_SUCESS);

    /*if (!passResetPasswordKey.currentState!.validate()) return;  // Form validation
    isLoading.value = true;  // Start loading state

    try {
      // Send request to API for OTP generation
      final response = await client.post(
        endPoint: ApiService.resetPasswordEndpoint,
        data: {
          "email": passResetEmailController.text.trim(),
          "password": passResetPasswordController.text,
          "confirm_password": passResetConfirmPasswordController.text,
        },
      );

      if (response["message"] != null) {
        *//*AuthSnackbarUtils.showSuccess(
          response['message'] ?? "Verify the OTP sent to your email",
        );*//*
        Future.delayed(const Duration(milliseconds: 200), () {
          Get.toNamed(Routes.PASS_RESET_SUCESS);
        });
      }
    } catch (e) {
      Get.snackbar(
          backgroundColor: AppColors.background,"Error", "Password Couldn't setup", snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false;  // End loading state
    }*/
  }



}
