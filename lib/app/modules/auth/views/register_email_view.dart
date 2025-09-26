import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/clippers/bottom_curve_clipper.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/custom_button.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/custom_text_fild.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/social_login_button.dart';
import 'package:hope_connect_ai_app/app/routes/app_pages.dart';
import 'package:hope_connect_ai_app/app/utils/validators.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/auth_controller.dart';

class RegisterEmailView extends GetView<AuthController> {
  const RegisterEmailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: false,
      body: LayoutBuilder(
        builder: (context, constraints) {
          print('size is: ${constraints.maxHeight} x ${constraints.maxWidth}');
          return Column(
            children: [
              // Top section
              SizedBox(
                height: 200.h, // scaled height
                child: Stack(
                  children: [
                    ClipPath(
                      clipper: BottomCurveClipper(),
                      child: Container(color: const Color(0xFF1A237E)),
                    ),
                    Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: EdgeInsets.only(top: 60.h),
                        child: RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 22.sp,
                              // scaled font size
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.22.w,
                              height: 32.h / 22.sp,
                            ),
                            children: const [
                              TextSpan(text: 'NHA Mobile Connect\n')
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Form & buttons (takes remaining space)
              Obx(() {
                return controller.isLoading.value?Center(child: CircularProgressIndicator()):
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: 24.w, right: 12.w),
                    child: Column(
                      children: [
                        SizedBox(height: 72.h),
                        // login title text
                        Text(
                          'Sign Up',
                          style: TextStyle(
                            fontSize: 24.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 20.h),

                        // TextFields
                        Form(
                          key: controller.regEmailKey,
                          child: CustomTextField(
                            controller: controller.regEmailController,
                            label: 'Email',
                            validator: Validator.email(),
                            hintText: 'Enter your email',
                          ),
                        ),


                        Spacer(flex: 1),
                        CustomButton(text: 'NEXT', onPressed: () {

                          /*// Trigger form validation
                        if (controller.regEmailKey.currentState?.validate() ?? false) {

                        } else {
                          // If not valid, show error messages
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Invalid input')),
                          );
                        }*/
                          controller.signupEmail();

                        }),
                        Spacer(flex: 2),
                        Text('Or', style: TextStyle(fontSize: 14.sp)),
                        Spacer(flex: 2),

                        SocialLoginButton(
                          text: 'Continue with Apple',
                          assetPath: 'assets/icons/google_icon_black.png',
                          onPressed: () {

                          },
                        ),
                        SizedBox(height: 20.h),
                        SocialLoginButton(
                          text: 'Continue with Google',
                          assetPath: 'assets/icons/apple_icon.png',
                          onPressed: () {

                          },
                        ),
                        SizedBox(height: 28.h),
                      ],
                    ),
                  ),
                );
              },)
            ],
          );
        },
      ),
    );
  }
}
