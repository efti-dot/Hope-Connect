import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../routes/app_pages.dart';
import '../../auth/views/widgets/custom_button.dart';


class ForgotPassSuccess extends StatelessWidget {
  const ForgotPassSuccess({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      backgroundColor: AppColors.background,
      body: Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 20.w),
        child: Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 120.h),
              Image.asset(ImagePath.successImage, width: 205.w, height: 205.h),
              SizedBox(height: 40.h),
              Text(
                'Success!',
                style: GoogleFonts.inter(
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  fontSize: 24.sp,
                  letterSpacing: .3.sp,
                ),

              ),
              SizedBox(height: 8.h,),
              Text(
                'Your Password Reset Successfully',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w400,
                  fontSize: 12.sp,
                ),
              ),
              Spacer(),
              CustomButton(text: 'OK', onPressed: (){
                Get.offAllNamed(Routes.LOGINREG);
              }),
              SizedBox(height: 64.h,),
            ],
          ),
        ),
      ),
    );
  }
}
