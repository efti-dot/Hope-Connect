import 'package:get/get.dart';
import 'package:hope_connect_ai_app/app/routes/app_pages.dart';

class SplashScreenController extends GetxController {

  @override
  void onInit() {
    super.onInit();
    print("SplashScreenController onInit");
    Future.delayed(
      const Duration(seconds: 2),
          () => Get.toNamed(Routes.AUTH),
    );

  }
}
