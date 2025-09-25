import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../utils/validators.dart';
import '../../auth/views/widgets/clippers/bottom_curve_clipper.dart';
import '../../auth/views/widgets/custom_button.dart';
import '../../auth/views/widgets/custom_text_fild.dart';
// import '../../auth/views/widgets/social_login_button.dart'; // Commented out as it's unused in this file
import '../controllers/forgot_pass_controller.dart';

class ForgotPassView extends GetView<ForgotPassController> {
  const ForgotPassView({super.key});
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
                        child: Column(
                          children: [
                            SizedBox(height: 72.h),
                            Text(
                              'Enter your email ',
                              style: TextStyle(
                                fontSize: 24.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            Form(
                              key: controller.passResetEmailKey,
                              child: CustomTextField(
                                controller: controller.passResetEmailController,
                                label: 'Email',
                                validator: Validator.email(),
                                hintText: 'Enter your email',
                              ),
                            ),
                            SizedBox(height: 28.h),
                            CustomButton(text: 'NEXT', onPressed: () {
                              controller.passResetEmailConfirm();
                            }),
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
