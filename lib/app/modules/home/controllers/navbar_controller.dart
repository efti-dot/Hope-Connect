import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/edit_profile_view.dart';
import 'package:hope_connect_ai_app/app/modules/home/views/favourite_screen_view.dart';
import 'package:hope_connect_ai_app/app/modules/home/views/home_view.dart';
import 'package:hope_connect_ai_app/app/modules/notification/views/notification_view.dart';

import '../views/main_home.dart';


class BottomNavController extends GetxController {


  int currentIndex = 0;
  final screens = [
    FavoritesScreen(),
    HomeView(),
    NotificationView(),
    EditProfileView(),

  ];

  void changeIndex(int index) {
    currentIndex = index;
    update();
  }
}