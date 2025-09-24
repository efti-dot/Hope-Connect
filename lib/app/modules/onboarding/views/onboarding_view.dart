import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/custom_button.dart';
import 'package:hope_connect_ai_app/app/modules/onboarding/views/clippers/onboarding_clipper.dart';
import '../../../core/constants/app_colors.dart';
import '../controllers/onboarding_controller.dart';
import '../modle/onboarding_model.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: controller.pageController,
              onPageChanged: controller.onPageChanged,
              itemCount: controller.onboardingItems.length,
              itemBuilder: (context, index) {
                final item = controller.onboardingItems[index];
                return OnboardingPage(item: item);
              },
            ),
          ),
          _buildIndicator(),
          _buildContinueButton(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildIndicator() {
    return Obx(
      () => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          controller.onboardingItems.length,
          (index) {
            bool isCurrent = controller.currentPage.value == index;
            return AnimatedContainer(
              duration: Duration(microseconds: 600),
            width: isCurrent?25:8,
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(isCurrent?10.r:100.r),
              color: isCurrent
                  ? AppColors.buttonColor
                  : Colors.grey[300],
            ),
          );
          },
        ),
      ),
    );
  }

  Widget _buildContinueButton() {
    return Obx(
      () => Container(
        margin: const EdgeInsets.all(20),
        width: double.infinity,
        child: CustomButton(
          text:
              controller.currentPage.value ==
                  controller.onboardingItems.length - 1
              ? "Get Started"
              : "Continue",
          onPressed: controller.nextPage,
        ),

        /*ElevatedButton(
          onPressed: controller.nextPage,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            controller.currentPage.value == controller.onboardingItems.length - 1
                ? "Get Started"
                : "Continue",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),*/
      ),
    );
  }
}

class OnboardingPage extends StatelessWidget {
  final OnboardingItem item;

  const OnboardingPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipPath(
              clipper: OnboardingClipper(),
              child: Container(
                width: double.infinity,
                height: constraints.maxHeight * .6,
                decoration: BoxDecoration(
                  image: DecorationImage(image: AssetImage(item.imagePath), fit: BoxFit.fill),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsetsGeometry.only(left: 26.w, right: 26.w, bottom: 14.h, top: 36.h),
                child: Column(
                  children: [
                    Spacer(flex: 1,),
                    Text(
                      item.title,
                      style:GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 20.sp,
                        letterSpacing: 0,
                        color: Color(0xFF212121),
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16.h,),

                    Text(
                      item.description,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w400,
                        fontSize: 12.sp,
                        letterSpacing: 0,
                        color: Color(0xFF6C6C6C),
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    Spacer(flex: 1,),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
