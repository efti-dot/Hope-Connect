import 'package:flutter/material.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_constants.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/build_tag_icon.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/clippers/bottom_curve_clipper.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/custom_button.dart';
import 'package:hope_connect_ai_app/app/routes/app_pages.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/auth_controller.dart';

class RegisterOtpView extends GetView<AuthController> {
  const RegisterOtpView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      //resizeToAvoidBottomInset: true,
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
                              TextSpan(text: 'NHA Mobile Connect'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              //body section
              // Form & buttons (takes remaining space)
              Obx(() {
                return controller.isLoading.value?Center(child: CircularProgressIndicator()):

                Expanded(
                  child: SingleChildScrollView(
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
                          //otp massage section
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
                                  text: controller.regEmailController.text,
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

                          //otp box fields
                          OtpTextField(
                            numberOfFields: 4,
                            borderColor: Color(0xFF0B054C),
                            contentPadding: EdgeInsets.zero,
                            textStyle: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                              fontSize: 28,
                            ),
                            showFieldAsBox: true,
                            // Track the OTP as the user types
                            onCodeChanged: (String code) {
                              controller.otpValue = code;  // Directly set the value of the current field
                              print('Current OTP value: ${controller.otpValue}');
                              // Optionally, combine all values from the fields here
                            },
                            // Once all fields are filled, combine the final OTP
                            onSubmit: (String otp) {
                              // otp contains the full OTP value when all fields are filled
                              controller.otpValue = otp;  // Combined OTP
                              print('Final OTP: ${controller.otpValue}');
                              controller.submitOtp();  // Submit the OTP
                            },
                          ),



                          SizedBox(height: 48.h),
                          //next button
                          CustomButton(text: 'Next', onPressed:()=>controller.submitOtp()),
                        ],
                      ),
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
