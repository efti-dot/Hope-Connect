import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/build_tag_icon.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/clippers/bottom_curve_clipper.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/custom_button.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/custom_text_fild.dart';
// import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/social_login_button.dart'; // Unused
// import 'package:hope_connect_ai_app/app/routes/app_pages.dart'; // Unused
import 'package:hope_connect_ai_app/app/utils/validators.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../controllers/auth_controller.dart';

class RegisterPassView extends GetView<AuthController> {
  const RegisterPassView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      //appBar: AppBar(backgroundColor: Colors.white,),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // print('size is: ${constraints.maxHeight} x ${constraints.maxWidth}'); // Can be removed if not needed
          return SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 18.0, top: 8),
                    child: IconButton(
                      icon: Icon(Icons.arrow_back_ios, color: Color(0xFFB35646), size: 20.sp),
                      onPressed: () => Get.back(),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
            
                // Top section (remains the same)
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 30),
            
                  child: Image.asset("assets/images/home_image.png", fit: BoxFit.contain, width: double.infinity, height: 100,),
                ),
            
                const SizedBox(height: 35),
            
                // Body section
                Expanded(
                  child: Container(
            
                    decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40))
                    ),
                    child: Obx(() {
                      return Stack(
                        children: [
                          // Main content (always present)
                          SingleChildScrollView(
                            padding: EdgeInsets.only(
                              bottom: MediaQuery.of(context).viewInsets.bottom,
                            ),
                            child: Padding(
                              padding: EdgeInsets.only(
                                left: 24.w,
                                right: 12.w,
                                top: 10.h,
                              ),
                              child: Form(
                                key: controller.regPasswordKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    buildTagIcon(ImagePath.msgIconPath),
                                    RichText(
                                      text: TextSpan(
                                        style: TextStyle(
                                          color: Color(0xFF505050),
                                        ),
                                        children: [
                                          TextSpan(
                                            text: 'Create New Password\n',
                                            style: GoogleFonts.poppins(
                                                fontSize: 20.sp,
                                                fontWeight: FontWeight.w600,
                                                height: 2
                                            ),
                                          ),
                                          TextSpan(
                                            text:
                                            'Create a strong password to keep\nyour account safe.',
                                            style: GoogleFonts.poppins(
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w400,
                                                color: Color(0xFF505050),
                                                height: 2
                                            ),
                                          ),
                                        ],
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    SizedBox(height: 40.h),
                                    CustomTextField(
                                      label: 'Create Password*',
                                      hintText: 'Enter new password',
                                      obscureText: true,
                                      isPasswordField: true,
                                      prefixIcon: Icon(Icons.lock_outline),
                                      controller: controller.regPasswordController,
                                      validator: Validator.password(),
                                    ),
                                    SizedBox(height: 10.h),
                                    CustomTextField(
                                      label: 'Confirm Password*',
                                      hintText: 'Repeat password',
                                      obscureText: true,
                                      prefixIcon: Icon(Icons.lock_outline),
                                      isPasswordField: true,
                                      controller: controller.regConfirmPasswordController,
                                      suffixIcon: Icon(Icons.visibility_sharp),
                                      //validator: Validator.confirmPassword(controller.regPasswordController.text),
                                    ),
                                    SizedBox(height: 18.h,),
                                    buildRules('Must be at list 8 chractes'),
                                    SizedBox(height: 12.h,),
                                    buildRules('Must contain one special character'),
                                    SizedBox(height: 18.h,),
                                    CustomButton(text: 'Submit', onPressed: () {
                                      controller.setupPassword();
                                    }),
                                  ],
                                ),
                              ),
                            ),
                          ),
            
                          // Loading overlay (conditional)
                          if (controller.isLoading.value) ...[
                            Positioned.fill(
                              child: Container(
                                color: Colors.black.withOpacity(0.1),
                              ),
                            ),
                            const Center(child: CircularProgressIndicator()),
                          ],
                        ],
                      );
                    }),
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }
  Widget buildRules(String title){
    return Row(
      children: [
        Container(
          padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 3.w),
          width: 12.w,
          height: 12.h,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.buttonColor
          ),
          child: Image.asset(ImagePath.tickIcon),
        ),
        SizedBox(width: 6.w,),
        Text(title, style: GoogleFonts.poppins(
            fontSize: 12.sp,
            fontWeight: FontWeight.w400,
            color: Color(0xFF242424)
        ),)
      ],
    );
  }
}
