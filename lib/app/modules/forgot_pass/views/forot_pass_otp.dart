import 'package:flutter/material.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
// import 'package:get/get_state_manager/src/simple/get_view.dart'; // Redundant with GetView from get.dart
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../auth/views/widgets/build_tag_icon.dart';
import '../../auth/views/widgets/clippers/bottom_curve_clipper.dart';
import '../../auth/views/widgets/custom_button.dart';
import '../controllers/forgot_pass_controller.dart';


class ForgotPassOtpView extends GetView<ForgotPassController> {
  const ForgotPassOtpView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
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
                              TextSpan(text: 'NHA Mobile Connect\n'),
                              TextSpan(text: 'App'), // This was present in the original, keeping it.
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Body section
              Expanded(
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
                            top: 68.h,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              buildTagIcon(ImagePath.msgIconPath),
                              RichText(
                                text: TextSpan(
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.black87,
                                    fontFamily: 'Roboto',
                                  ),
                                  children: [
                                    TextSpan(
                                      text: 'Check your Email\n',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                        height: 2.0,
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'We sent a code to\n',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.black54,
                                        height: 1.8,
                                      ),
                                    ),
                                    TextSpan(
                                      text: controller.passResetEmailController.text,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.blue[700],
                                        height: 1.8,
                                      ),
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 48.h),
                              OtpTextField(
                                numberOfFields: 4,
                                borderColor: Color(0xFF0B054C),
                                contentPadding: EdgeInsets.zero,
                                textStyle: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 28,
                                ),
                                showFieldAsBox: true,
                                onCodeChanged: (String code) {
                                  controller.otpValue = code;
                                },
                                onSubmit: (String otp) {
                                  controller.otpValue = otp;
                                  controller.passResetOtpConfirm();
                                },
                              ),
                              SizedBox(height: 48.h),
                              CustomButton(text: 'Next', onPressed:()=>controller.passResetOtpConfirm()),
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
              )
            ],
          );
        },
      ),
    );
  }
}
