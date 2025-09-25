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

class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: false,
      body: LayoutBuilder(
        builder: (context, constraints) {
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
                              TextSpan(text: 'NHA Mobile Connect'),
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
                      // Form content (always present)
                      Padding(
                        padding: EdgeInsets.only(left: 24.w, right: 12.w),
                        child: Form(
                          key: controller.signInKey,
                          child: Column(
                            children: [
                              Spacer(flex: 4),
                              // login title text
                              Text(
                                'Login Your Account',
                                style: TextStyle(
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Spacer(flex: 1),
                              // TextFields
                              CustomTextField(
                                label: 'Email',
                                hintText: 'Enter your email',
                                controller: controller.loginEmailController,
                                validator: Validator.email(),
                              ),
                              SizedBox(height: 10.h),
                              CustomTextField(
                                isPasswordField: true,
                                controller: controller.loginPasswordController,
                                label: 'Password',
                                hintText: '********',
                                obscureText: true,
                                //validator: Validator.password(),
                                suffixIcon: Icon(
                                  Icons.visibility_outlined,
                                  color: Color(0xFF0B054C),
                                ),
                              ),

                              Spacer(flex: 1),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () {
                                    Get.toNamed(Routes.FORGOT_PASS);
                                  },
                                  child: Text(
                                    'Forgot Password ?',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 16.sp,
                                      height: 1.6,
                                      letterSpacing: 0,
                                      color: Color(0xFF3B2E2A),
                                    ),
                                  ),
                                ),
                              ),
                              Spacer(flex: 1),

                              CustomButton(
                                text: 'NEXT',
                                onPressed: () {
                                  controller.signInWithEmail();
                                  //Get.offAllNamed(Routes.HOME);
                                },
                              ),

                              Spacer(flex: 2),
                              Text('Or', style: TextStyle(fontSize: 14.sp)),
                              Spacer(flex: 2),

                              /*      SocialLoginButton(
                                text: 'Continue with Apple',
                                assetPath: 'assets/icons/apple_icon.png',
                                onPressed: () {},
                              ),
                              Spacer(flex: 1),*/
                              SocialLoginButton(
                                text: 'Continue with Google',
                                assetPath:
                                    'assets/icons/google_icon_colored.png',
                                onPressed: controller.googleLogin,
                              ),
                              Spacer(flex: 3),
                            ],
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
            ],
          );
        },
      ),
    );
  }
}
