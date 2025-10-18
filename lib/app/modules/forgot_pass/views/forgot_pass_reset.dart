import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/modules/forgot_pass/controllers/forgot_pass_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../utils/validators.dart';
import '../../auth/views/widgets/build_tag_icon.dart';
import '../../auth/views/widgets/clippers/bottom_curve_clipper.dart';
import '../../auth/views/widgets/custom_button.dart';
import '../../auth/views/widgets/custom_text_fild.dart';

class ForgotPassResetView extends GetView<ForgotPassController> {
  const ForgotPassResetView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      //resizeToAvoidBottomInset: true,
      body: LayoutBuilder(
        builder: (context, constraints) {
          //print('size is: ${constraints.maxHeight} x ${constraints.maxWidth}');
          return Column(
            children: [
              // Top section
              SafeArea(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 18.0, top: 8),
                    child: IconButton(
                      icon: Icon(Icons.arrow_back_ios, color: Color(0xFFB35646), size: 20.sp),
                      onPressed: () => Get.back(),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10.h,),
              // Top section (remains the same)
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 30),

                child: Image.asset("assets/images/home_image.png", fit: BoxFit.contain, height: 100,),
              ),
              SizedBox(height: 20,),
              //body section
              // Form & buttons (takes remaining space)
              Obx(() {
                return controller.isLoading.value
                    ? Center(child: CircularProgressIndicator())
                    : Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40))
                          ),
                          child: SingleChildScrollView(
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
                                key: controller.passResetPasswordKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    buildTagIcon(ImagePath.msgIconPath),
                                    //otp massage section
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

                                              height: 2,
                                            ),
                                          ),
                                          TextSpan(
                                            text:
                                                'your new password  must be different\nto previously used Passwords.',
                                            style: GoogleFonts.poppins(
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w400,
                                              color: Color(0xFF505050),
                                              height: 2,
                                            ),
                                          ),
                                        ],
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    SizedBox(height: 40.h),
                                    // TextFields
                                    CustomTextField(
                                      label: 'Create Password*',
                                      hintText: 'Enter a password',
                                      prefixIcon: Icon(Icons.lock_outline),
                                      obscureText: true,
                                      isPasswordField: true,
                                      controller:
                                          controller.passResetPasswordController,
                                      validator: Validator.password(),
                                    ),
                                    SizedBox(height: 10.h),
                                    CustomTextField(
                                      label: 'Confirm Password*',
                                      hintText: 'Repeat password',
                                      prefixIcon: Icon(Icons.lock_outline),
                                      obscureText: true,
                                      isPasswordField: true,
                                      controller: controller
                                          .passResetConfirmPasswordController,
                                      suffixIcon: Icon(Icons.visibility_sharp),
                                      validator: Validator.confirmPassword(
                                        controller
                                            .passResetPasswordController
                                            .text,
                                      ),
                                    ),
                                    SizedBox(height: 18.h),
                                    buildRules('Must be at list 8 chractes'),
                                    SizedBox(height: 12.h),
                                    buildRules(
                                      'Must contain one special character',
                                    ),
                                    SizedBox(height: 18.h),
                                    //next button
                                    CustomButton(
                                      text: 'Submit',
                                      onPressed: () {
                                        controller.passResetPasswordSetup();
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
              }),
            ],
          );
        },
      ),
    );
  }

  Widget buildRules(String title) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 3.w),
          width: 12.w,
          height: 12.h,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.buttonColor,
          ),
          child: Image.asset(ImagePath.tickIcon),
        ),
        SizedBox(width: 6.w),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 12.sp,
            fontWeight: FontWeight.w400,
            color: Color(0xFF242424),
          ),
        ),
      ],
    );
  }
}
