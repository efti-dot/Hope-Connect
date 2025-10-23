import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../utils/validators.dart';
import '../../auth/views/widgets/custom_button.dart';
import '../../auth/views/widgets/custom_text_fild.dart';
import '../controllers/forgot_pass_controller.dart';

class ForgotPassView extends GetView<ForgotPassController> {
  const ForgotPassView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: const Color(0xFFB35646), size: 20.sp),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        return Stack(
          children: [
            // ✅ Scrollable content
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      SizedBox(height: 30.h),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 30.w),
                        child: Image.asset(
                          "assets/images/home_image.png",
                          fit: BoxFit.contain,
                        ),
                      ),
                      SizedBox(height: 50.h),

                      // Expanded container section
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(40),
                              topRight: Radius.circular(40),
                            ),
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
                          child: Column(
                            children: [
                              Text(
                                'Enter your email',
                                style: GoogleFonts.inter(
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 20.h),
                              Form(
                                key: controller.passResetEmailKey,
                                child: CustomTextField(
                                  prefixIcon: const Icon(Icons.email_outlined),
                                  controller: controller.passResetEmailController,
                                  label: 'Email',
                                  validator: Validator.email(),
                                  hintText: 'Enter your email',
                                ),
                              ),
                              SizedBox(height: 28.h),
                              CustomButton(
                                text: 'NEXT',
                                onPressed: () {
                                  controller.passResetEmailConfirm();
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ✅ Loading overlay
            if (controller.isLoading.value)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.1),
                  child: const Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        );
      }),
    );
  }
}
