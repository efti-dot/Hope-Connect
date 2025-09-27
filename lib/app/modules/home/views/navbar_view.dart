
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controllers/navbar_controller.dart';


class BottomNavigationView extends StatelessWidget {
  const BottomNavigationView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BottomNavController>(
      init: BottomNavController(),
      builder: (bottomNavController) {
        return Scaffold(
          body: bottomNavController.screens[bottomNavController.currentIndex],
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
        );
      },
    );
  }
}