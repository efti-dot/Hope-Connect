import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/edit_profile_view.dart';
import 'package:hope_connect_ai_app/app/modules/home/views/chat_page_view.dart';
import 'package:hope_connect_ai_app/app/modules/notification/views/notification_view.dart';

import '../../../core/constants/app_constants.dart';
import '../../edit_profile/views/profile_page.dart';
import '../views/main_home.dart';
import '../views/map_view.dart';


class BottomNavController extends GetxController {


  int currentIndex = 0;
  final screens = [
    MainHomeView(),
    ServicesPage(),
    NotificationView(),
    ChatPageView(),
  ];
  final titles = [
    Text('Home', style: GoogleFonts.poppins(
      fontSize: 18.sp,
      fontWeight: FontWeight.w600,
      height: 1.6,
      letterSpacing: 0,
      color: const Color(0xFF202325),
    ),),
    Row(
      children: [
        Container(
          width: 44.w,
          height: 44.h,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
          ),
          child: Image.asset(
            ImagePath.chatBotIcon,
            width: 24.w,
            height: 24.h,
          ),
        ),
        SizedBox(width: 12.w),
        // Title and active status
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Connect AI',
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                height: 1.6,
                letterSpacing: 0,
                color: const Color(0xFF202325),
              ),
            ),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFF7DDE86),
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 4.w),
                Text(
                  'Always active',
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0,
                    color: const Color(0xFF72777A),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    Text('Alerts', style: GoogleFonts.poppins(
      fontSize: 18.sp,
      fontWeight: FontWeight.w600,
      height: 1.6,
      letterSpacing: 0,
      color: const Color(0xFF202325),
    ),),
    Text('Profile', style: GoogleFonts.poppins(
      fontSize: 18.sp,
      fontWeight: FontWeight.w600,
      height: 1.6,
      letterSpacing: 0,
      color: const Color(0xFF202325),
    ),),
  ];


  void changeIndex(int index) {
    currentIndex = index;
    update();
  }
}