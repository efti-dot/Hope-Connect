import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../routes/app_pages.dart';

class SplashController extends GetxController {

  @override
  void onInit(){
    super.onInit();
    print('on init;ladskfj;alskdjf;aslkjdfa;sdlf');
  }
  @override
  void onReady() async {
    print('on readyasdlk;fja;sldkfj;asldkjfa');
    super.onReady();

    // Now, all the asynchronous logic lives here
    final box = GetStorage();
    final token = box.read('access');

    final loggedIn = token != null;
    print("token is: $token");


    // Now, perform the navigation
    await Future.delayed(Duration(seconds: 2));

    if (loggedIn) {
      Get.offAllNamed(Routes.HOME);
    } else {
      Get.offAllNamed(Routes.ONBOARDING);
    }
  }

  // ⭐️ This is no longer async, as it only performs a synchronous read.
  bool loggedIN() {
    final box = GetStorage();
    final token = box.read('access');
    print("token is: $token");
    return token != null;
  }
}
