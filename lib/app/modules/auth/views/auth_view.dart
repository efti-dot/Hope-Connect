import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_colors.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/clippers/bottom_curve_clipper.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/custom_button.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/custom_social_button.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/social_login_button.dart';

import '../../../routes/app_pages.dart';
import '../controllers/auth_controller.dart';

class AuthView extends GetView<AuthController> {
  const AuthView({super.key});

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Show exit confirmation dialog when the back button is pressed
        return _showExitDialog(context);
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            SizedBox(height: 85),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 30),

              child: Image.asset(
                "assets/images/home_image.png",
                fit: BoxFit.contain,
              ),
            ),

            const SizedBox(height: 35),

            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(40),
                    topRight: Radius.circular(40),
                  ),
                ),
                child: Column(
                  children: [
                    SizedBox(height: 20.h),
                    // Welcome text
                    Text(
                      "Welcome to",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.merriweather(
                        fontSize: 24,
                        // font-size: 40px
                        fontWeight: FontWeight.w700,
                        // font-weight: 700 (bold)
                        fontStyle: FontStyle.normal,
                        // Bold is handled by weight, not style
                        color: const Color(0xFF212121),
                        // #212121
                        height: 1.6,
                        // line-height: 160% → 160% of fontSize
                        letterSpacing: 0, // letter-spacing: 0%
                      ),
                    ),

                    const SizedBox(height: 8),
                    Text(
                      "NHA Mobile Connect",
                      style: GoogleFonts.merriweather(
                        fontSize: 18,
                        // font-size: 40px
                        fontWeight: FontWeight.w500,
                        // font-weight: 700 (bold)
                        fontStyle: FontStyle.normal,
                        // Bold is handled by weight, not style
                        color: const Color(0xFF212121),
                        // #212121
                        height: 1.6,
                        // line-height: 160% → 160% of fontSize
                        letterSpacing: 0, // letter-spacing: 0%
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Buttons
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: Column(
                        children: [
                          CustomButton(
                            bgColor: Color(0xFF5A7A8A),
                            text: "Skip Login",
                            onPressed: () {
                              Get.offAndToNamed(Routes.NAVBAR);
                            },
                          ),
                          const SizedBox(height: 15),
                          CustomButton(
                            text: "Log In",
                            onPressed: () {
                              Get.toNamed(Routes.LOGINREG);
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Sign up text
                    Padding(
                      padding: EdgeInsetsGeometry.symmetric(horizontal: 30),
                      child: Row(
                        children: [
                          Expanded(child: Divider()),
                          TextButton(
                            onPressed: () {
                              /*Get.toNamed(Routes.REGEMAIL);*/
                            },
                            child: const Text(
                              "Or login with",
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF0A0047),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Expanded(child: Divider()),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    Padding(
                      padding: EdgeInsetsGeometry.symmetric(horizontal: 25.w),
                      child: Column(
                        children: [
                          SocialLoginButton(
                            text: 'Google',
                            assetPath: 'assets/icons/google_icon_colored.png',
                            onPressed: controller.googleLogin,
                          ),
                          if (Platform.isIOS) ...[
                            SizedBox(height: 10.h),
                            SocialLoginButton(
                              text: 'Apple',
                              assetPath: 'assets/icons/apple_icon.png',
                              onPressed: controller.appleLogin,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _showExitDialog(BuildContext context) async {
    // Show confirmation dialog to exit the app
    return await showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text('Exit App'),
              content: Text('Do you want to exit the app?'),
              actions: [
                TextButton(
                  onPressed: () {
                    // If the user clicks 'Cancel', don't exit the app
                    Navigator.of(context).pop(false);
                  },
                  child: Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    // If the user clicks 'Yes', exit the app
                    Navigator.of(context).pop(true);
                  },
                  child: Text('Yes'),
                ),
              ],
            );
          },
        ) ??
        false; // Default to false if dialog is dismissed
  }
}
