import 'package:get/get.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/controllers/edit_profile_controller.dart';
import 'package:hope_connect_ai_app/app/modules/home/controllers/favorite_controller.dart';
import 'package:hope_connect_ai_app/app/modules/home/controllers/navbar_controller.dart';
import 'package:hope_connect_ai_app/app/modules/notification/controllers/notification_controller.dart';

import '../controllers/home_controller.dart';
import '../controllers/shelter_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());

    Get.lazyPut<BottomNavController>(() => BottomNavController());
    Get.lazyPut<NotificationController>(() => NotificationController());
    Get.lazyPut<EditProfileController>(() => EditProfileController());
    //Get.lazyPut<FavoritesController>(() => FavoritesController());
    Get.lazyPut<ShelterController>(() => ShelterController());
    //Get.lazyPut<FavoritesController>(() => FavoritesController());
  }
}
