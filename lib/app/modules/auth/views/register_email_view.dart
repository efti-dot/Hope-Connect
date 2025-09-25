import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/clippers/bottom_curve_clipper.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/custom_button.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/custom_text_fild.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/social_login_button.dart';
// import 'package:hope_connect_ai_app/app/routes/app_pages.dart'; // Unused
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
          // print('size is: ${constraints.maxHeight} x ${constraints.maxWidth}'); // Can be removed if not needed
          return Column(
            children: [
              // Top section (remains the same)
              SizedBox(
                height: 200.h, 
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
              Expanded(
                child: Obx(() {
                  return Stack(
                    children: [
                      // Main content (always present)
                      Padding(
                        padding: EdgeInsets.only(left: 24.w, right: 12.w),
                        child: Column(
                          children: [
                            SizedBox(height: 72.h),
                            Text(
                              'Sign Up',
                              style: TextStyle(
                                fontSize: 24.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 20.h),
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
                              controller.signupEmail();
                            }),
                            Spacer(flex: 2),
                            Text('Or', style: TextStyle(fontSize: 14.sp)),
                            Spacer(flex: 2),
                            SocialLoginButton(
                              text: 'Continue with Apple',
                              assetPath: 'assets/icons/google_icon_black.png', // Assuming this was a placeholder
                              onPressed: () {},
                            ),
                            SizedBox(height: 20.h),
                            SocialLoginButton(
                              text: 'Continue with Google',
                              assetPath: 'assets/icons/apple_icon.png', // Assuming this was a placeholder
                              onPressed: () {},
                            ),
                            SizedBox(height: 28.h),
                          ],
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
              )
            ],
          );
        },
      ),
    );
  }
}
