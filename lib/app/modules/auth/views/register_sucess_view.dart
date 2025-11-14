import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_constants.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/custom_button.dart';
import 'package:hope_connect_ai_app/app/routes/app_pages.dart';

import '../../../core/constants/app_colors.dart';

class RegisterSucessView extends GetView {
  const RegisterSucessView({super.key});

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
              SizedBox(height: 80.h),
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
                'Your Account Created Successfully',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w400,
                  fontSize: 12.sp,
                ),
              ),
              Spacer(),
              CustomButton(text: 'OK', onPressed: () async {
                // Small delay to ensure any pending operations complete
                await Future.delayed(const Duration(milliseconds: 100));
                // Navigate to login page, clearing the registration flow
                // The AuthBinding will ensure the controller is available and recreated if needed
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
