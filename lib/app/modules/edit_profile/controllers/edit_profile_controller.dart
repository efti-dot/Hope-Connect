import 'package:get/get.dart';

class EditProfileController extends GetxController {
  var name = ''.obs;
  var dob = ''.obs;
  var email = ''.obs;
  var phoneCode = '+1 (US)'.obs;
  var phoneNumber = ''.obs;

  void logout() {
    // handle logout logic here
    print("User Logged Out");
  }
}
