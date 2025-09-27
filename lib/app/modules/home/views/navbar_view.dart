
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/modules/home/views/widgets/custom_drawer.dart';

import '../../../core/constants/app_constants.dart';
import '../../../routes/app_pages.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/home_controller.dart';
import '../controllers/navbar_controller.dart';
import '../utils/address_utils.dart';


class BottomNavigationView extends GetView<HomeController> {
  const BottomNavigationView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {

    return GetBuilder<BottomNavController>(
      init: BottomNavController(),
      builder: (bottomNavController) {
        return WillPopScope(
          onWillPop: () async {
            return _showExitDialog(context);
          },
          child: Scaffold(
            drawer: const CustomDrawer(),
            body: SafeArea(
              child: Column(
                children: [
                  // Title bar
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    height: 44.h,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // This button will open the drawer
                        Builder( // ✨ Add Builder here
                          builder: (context) => InkWell(
                            onTap: () async {
                              // Use the context from the Builder to open the drawer
                              Scaffold.of(context).openDrawer(); // ✨ Use Builder's context
                              if (controller.isLoggedIn.value) {
                                await controller.profileResponse();
                              }
                            },
                            child: Image.asset(
                              ImagePath.dropdownIcon,
                              width: 44.w,
                              height: 44.h,
                            ),
                          ),
                        ),

                        bottomNavController.titles[bottomNavController.currentIndex],
                        SizedBox(width: 44.w,),
                        // Notification and location permission buttons
                        /*InkWell(
                          onTap: () async {
                            if (controller.isLoggedIn.value) {
                              Get.toNamed(Routes.NOTIFICATION);
                            } else {
                              AuthSnackbarUtils.showError(
                                'Create an account to get notifications',
                              );
                            }
                          },
                          child: Image.asset(
                            ImagePath.bellIcon,
                            width: 30.w,
                            height: 30.h,
                            color: Colors.black,
                          ),
                        ),*/
                        /*SizedBox(width: 4.w),
                        InkWell(
                          onTap: () async {
                            controller.userAddress = await fetchUserAddress();
                          },
                          child: Image.asset(
                            ImagePath.locationIcon,
                            width: 30.w,
                            height: 30.h,
                            color: Colors.black,
                          ),
                        ),*/
                      ],
                    ),
                  ),
                  Expanded(child: bottomNavController.screens[bottomNavController.currentIndex]),
                ],
              ),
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
                  border: Border(
                    top: BorderSide(
                      color: Colors.grey.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                ),
                child: BottomNavigationBar(
                  elevation: 20,
                  type: BottomNavigationBarType.fixed,
                  selectedFontSize: 0,
                  unselectedFontSize: 0,
                  backgroundColor: Colors.white,
                  selectedItemColor: Colors.black,
                  showUnselectedLabels: false,
                  currentIndex: bottomNavController.currentIndex,
                  onTap: bottomNavController.changeIndex,
                  items: [
                    BottomNavigationBarItem(
                      activeIcon: Padding(
                        padding: EdgeInsets.only(top: 8.sp),
                        child: Column(
                          children: [
                            const Icon(Icons.home, color: Color(0xff2563EB)),
                            const SizedBox(height: 5),
                            Text(
                              'Home',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w500,
                                fontSize: 11.sp,
                                color: const Color(0xff2563EB),
                              ),
                            ),
                          ],
                        ),
                      ),
                      icon: const Icon(Icons.home, color: Color(0xff4A739C)),
                      label: "",
                    ),
                    BottomNavigationBarItem(
                      activeIcon: Padding(
                        padding: EdgeInsets.only(top: 8.sp),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.chat,
                              color: Color(0xff2563EB),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Chatbot',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w500,
                                fontSize: 11.sp,
                                color: const Color(0xff2563EB),
                              ),
                            ),
                          ],
                        ),
                      ),
                      icon: const Icon(
                        Icons.chat,
                        color: Color(0xff4A739C),
                      ),

                      label: "",
                    ),
                    BottomNavigationBarItem(
                      activeIcon: Padding(
                        padding: EdgeInsets.only(top: 8.sp),
                        child: Column(
                          children: [
                            Icon(Icons.add_alert, color: Color(0xff2563EB)),
                            const SizedBox(height: 5),
                            Text(
                              'Alert',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w500,
                                fontSize: 11.sp,
                                color: const Color(0xff2563EB),
                              ),
                            ),
                          ],
                        ),
                      ),
                      icon: Icon(Icons.add_alert, color: Color(0xff4A739C)),
                      label: "",
                    ),
                    BottomNavigationBarItem(
                      activeIcon: Padding(
                        padding: EdgeInsets.only(top: 8.sp),
                        child: Column(
                          children: [
                            Icon(
                              Icons.person,
                              color: Color(0xff2563EB),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Profile',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w500,
                                fontSize: 11.sp,
                                color: const Color(0xff2563EB),
                              ),
                            ),
                          ],
                        ),
                      ),
                      icon: Icon(
                        Icons.person,
                        color: Color(0xff4A739C),
                      ),
                      label: "",
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }


  void hideKeyboard(BuildContext context) {
    FocusScope.of(context).unfocus();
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
}