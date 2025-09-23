import 'package:get/get.dart';

import '../../../core/constants/api_class.dart';
import '../../../core/http_client/client.dart';
import '../../../routes/app_pages.dart';
import '../../auth/controllers/auth_controller.dart';

class EditProfileController extends GetxController {
  var name = ''.obs;
  var dob = ''.obs;
  var email = ''.obs;
  var phoneCode = '+1 (US)'.obs;
  var phoneNumber = ''.obs;

  final BaseApiClient client = BaseApiClient();
  final ApiService baseUrl = ApiService();
  var isLoading = false.obs;

  // Method for email signup request
  Future<void> logOut() async {
    Get.toNamed(Routes.AUTH);///todo remove this line
    try {
      // Send request to API for OTP generation
      final response = await client.post(
        endPoint: ApiService.registerOtpRequest,
        data: {
          "refresh": '',
        },
      );

      print("Signup Success: $response");

      if (response["message"] != null) {
        AuthSnackbarUtils.showSuccess(
          response['message'] ?? "Signed Out",
        );
        Future.delayed(const Duration(milliseconds: 200), () {
          Get.toNamed(Routes.AUTH); // Navigate to OTP page
        });
      }
    } catch (e) {
      print("SignOut Failed: $e");
      Get.snackbar("Error", e.toString(), snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false; // End loading state
    }
  }
}
