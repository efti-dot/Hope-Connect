
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/modules/home/controllers/home_controller.dart';
import 'package:hope_connect_ai_app/app/modules/home/views/widgets/custom_drawer.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../controllers/navbar_controller.dart';


class BottomNavigationView extends StatelessWidget {
  const BottomNavigationView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());
    return GetBuilder<BottomNavController>(
      init: BottomNavController(),
      builder: (bottomNavController) {
        return WillPopScope(
          onWillPop: () async {
            return _showExitDialog(context);
          },
          child: Scaffold(
            //drawer: CustomDrawer(),
            body: SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: bottomNavController.screens[bottomNavController.currentIndex],
            ),
            bottomNavigationBar:
            /// If you want to remove splash effect from bottom navigation then use the theme below.
            Theme(
              data: ThemeData(
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  boxShadow: [
                    BoxShadow(
                      offset: Offset(0, 3),
                      blurRadius: 5,
                      color: Colors.grey,
                    ),
                  ],
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(14.sp),
                    topRight: Radius.circular(14.sp),
                  )
                ),
                child: BottomNavigationBar(
                  elevation: 20,
                  type: BottomNavigationBarType.fixed,
                  selectedFontSize: 11.sp,
                  unselectedFontSize: 11.sp,
                  backgroundColor: AppColors.background,
                  selectedItemColor: Color(0xFF0B054C),
                  unselectedItemColor: Color(0xFFA3A5B0),
                  showSelectedLabels: true,
                  showUnselectedLabels: true,
                  currentIndex: bottomNavController.currentIndex,
                  onTap: bottomNavController.changeIndex,
                  items: [
                    BottomNavigationBarItem(
                      activeIcon: Padding(
                        padding: EdgeInsets.only(top: 8.sp),
                        child: Image.asset('assets/images/ic_home.png', color: Color(0xFF0B054C)),
                      ),
                      icon: Image.asset('assets/images/ic_home.png', color: Color(0xFFA3A5B0)),
                      label: "Home", // This is where the label should be
                    ),
                    BottomNavigationBarItem(
                      activeIcon: Padding(
                        padding: EdgeInsets.only(top: 8.sp),
                        child: Image.asset('assets/images/ic_chatbot.png', color: Color(0xFF0B054C)),
                      ),
                      icon: Image.asset('assets/images/ic_chatbot.png', color: Color(0xFFA3A5B0)),
                      label: "Chatbot", // This is where the label should be
                    ),
                    BottomNavigationBarItem(
                      activeIcon: Padding(
                        padding: EdgeInsets.only(top: 8.sp),
                        child: Image.asset('assets/images/ic_notification.png', color: Color(0xFF0B054C)),
                      ),
                      icon: Image.asset('assets/images/ic_notification.png', color: Color(0xFFA3A5B0)),
                      label: "Alert", // This is where the label should be
                    ),
                    BottomNavigationBarItem(
                      activeIcon: Padding(
                        padding: EdgeInsets.only(top: 8.sp),
                        child: Image.asset('assets/images/ic_profile_bottom.png', color: Color(0xFF0B054C)),
                      ),
                      icon: Image.asset('assets/images/ic_profile_bottom.png', color: Color(0xFFA3A5B0)),
                      label: "Profile", // This is where the label should be
                    ),
                  ],
                )
              ),
            ),
          ),
        );
      },
    );
  }
  Future<bool> _showExitDialog(BuildContext context) async {
    // Show confirmation dialog to exit the app
    return await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Exit App'),
          content: Text('Do you want to exit the app?'),
          actions: [
            TextButton(
              onPressed: () {
                // If the user clicks 'Cancel', don't exit the app
                Navigator.of(context).pop(false);
              },
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                // If the user clicks 'Yes', exit the app
                Navigator.of(context).pop(true);
              },
              child: Text('Yes'),
            ),
          ],
        );
      },
    ) ??
        false; // Default to false if dialog is dismissed
  }
  void hideKeyboard(BuildContext context) {
    FocusScope.of(context).unfocus();
  }
}