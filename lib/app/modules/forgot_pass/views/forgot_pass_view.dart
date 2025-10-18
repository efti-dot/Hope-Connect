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
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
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
              // Top section (remains the same)
              SizedBox(height: 85,),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 30),

                child: Image.asset("assets/images/home_image.png", fit: BoxFit.contain,),
              ),
              SizedBox(height: 50.h,),

              // Form & buttons (takes remaining space)
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40))
                  ),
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
                                  prefixIcon: Icon(Icons.email_outlined),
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
                ),
              )
            ],
          );
        },
      ),
    );
  }
}
