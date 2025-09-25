import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_constants.dart';

import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});
  @override
  Widget build(BuildContext context) {
    print('view loaded sucessfully');
    return Scaffold(
      body: GetBuilder<SplashController>(builder: (controller) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          decoration: BoxDecoration(
            color: Color(0xFF1C355E),
          ),
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.max,
              children: [
                Spacer(flex: 2,),
                Text('NHA Mobile Connect', textAlign: TextAlign.center,style: GoogleFonts.playfairDisplay(fontSize: 36.sp, fontWeight: FontWeight.w600, letterSpacing: 4.sp, color: Colors.white),),
                Spacer(flex: 1,),
                SizedBox(
                    width: 150.sp,
                    height: 150.sp,
                    child: Image.asset(ImagePath.appIcon)),
                SizedBox(height: 20.h,),
                Text('Connecting you to the help you need', textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 20.sp, letterSpacing: 0, fontWeight: FontWeight.w600, color: Colors.white),),
                Spacer(flex: 3,)

              ],
            ),
          ),
        );
      },)
    );
  }
}
