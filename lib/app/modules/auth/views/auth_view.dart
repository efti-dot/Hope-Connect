import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_colors.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/clippers/bottom_curve_clipper.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/custom_button.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/custom_social_button.dart';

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
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            ClipPath(
              clipper: BottomCurveClipper(),
              child: Container(
                width: double.infinity,
                height: 296,
                color: const Color(0xFF0A0047),

                child: FractionallySizedBox(
                  heightFactor: 0.45, // 50% of parent height
                  widthFactor: 0.45, // optional
                  child: Image.asset("assets/images/home_image.png"),
                ),
              ),
            ),

            const SizedBox(height: 35),

            // Welcome text
            Text(
              "Welcome to",
              textAlign: TextAlign.center,
              style: GoogleFonts.merriweather(
                fontSize: 40, // font-size: 40px
                fontWeight: FontWeight.w700, // font-weight: 700 (bold)
                fontStyle:
                    FontStyle.normal, // Bold is handled by weight, not style
                color: const Color(0xFF212121), // #212121
                height: 1.6, // line-height: 160% → 160% of fontSize
                letterSpacing: 0, // letter-spacing: 0%
              ),
            ),

            const SizedBox(height: 8),
            const Text(
              "NHA Mobile Connect",
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),

            const SizedBox(height: 30),

            // Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                children: [
                  CustomButton(
                    text: "Skip Login",
                    onPressed: () {
                      Get.offAndToNamed(Routes.NAVBAR);
                    },
                  ),
                  const SizedBox(height: 15),
                  CustomButton(
                    text: "Log In",
                    onPressed: () {
                      Get.toNamed(Routes.LOGIN);
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Sign up text
            TextButton(
              onPressed: () {
                Get.toNamed(Routes.REGEMAIL);
              },
              child: const Text(
                "Sign up with email",
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF0A0047),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Or continue with",
              style: TextStyle(color: Colors.black54),
            ),

            const SizedBox(height: 15),

            // Social buttons row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                //buildSocialButton("assets/icons/apple_icon.png"),
                const SizedBox(width: 20),
                GestureDetector(
                  onTap: controller.googleLogin,
                  child: buildSocialButton(
                    "assets/icons/google_icon_black.png",
                  ),
                ),
              ],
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
