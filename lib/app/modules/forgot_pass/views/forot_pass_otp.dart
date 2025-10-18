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
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          // print('size is: ${constraints.maxHeight} x ${constraints.maxWidth}'); // Can be removed if not needed
          return Column(
            children: [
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
                ),
              )
            ],
          );
        },
      ),
    );
  }
}
