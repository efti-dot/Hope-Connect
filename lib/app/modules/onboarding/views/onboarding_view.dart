import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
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
                return OnboardingPage(item: item, index: index);
              },
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            width: double.infinity,
            height: 100.h,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildIndicator(),
                const Spacer(),
                Obx(
                  () => Container(
                    margin: EdgeInsets.symmetric(vertical: 20.h),
                    child: _nextButton(
                      controller.currentPage.value == 2,
                      controller.nextPage,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 20.h),
        ],
      ),
    );
  }
  Widget _nextButton(bool isLastPage, VoidCallback onPressed,){
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.buttonColor,
        foregroundColor: Color(0xFF0A0047),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(40),
          side: BorderSide(
            color: AppColors.buttonColor,
            width: 1,
          ),
        ),
        elevation: 0,
      ),
      onPressed: onPressed,
      child: isLastPage?Text(
        'Get Started',
        style: GoogleFonts.poppins(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            height: 1.6,
            letterSpacing: 0,
          color: Colors.white
        ),
      ):Icon(Icons.navigate_next, color: Colors.white,),
    );
  }

  Widget _buildIndicator() {
    return Obx(
      () => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(controller.onboardingItems.length, (index) {
          bool isCurrent = controller.currentPage.value == index;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: isCurrent ? 25 : 8,
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(isCurrent ? 10.r : 100.r),
              color: isCurrent ? AppColors.buttonColor : Colors.grey[300],
            ),
          );
        }),
      ),
    );
  }

  /*Widget _buildContinueButton() {
    return
  }*/
}

class OnboardingPage extends StatelessWidget {
  final OnboardingItem item;
  final int index;

  const OnboardingPage({super.key, required this.item, required this.index});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight,
            ),
            child: IntrinsicHeight(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ClipPath(
                    clipper: index==0?OnboardingClipper():index==1?OnboardingClipperTwo():OnboardingClipperThree(),
                    child: Container(
                      width: double.infinity,
                      height: constraints.maxHeight * .6,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage(item.imagePath),
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: 26.w,
                        right: 26.w,
                        bottom: 14.h,
                        top: 36.h,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Spacer(flex: 1),
                          Text(
                            item.title,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 20.sp,
                              letterSpacing: 0,
                              color: const Color(0xFF212121),
                              height: 1.5,
                            ),
                            textAlign: TextAlign.start,
                          ),
                          SizedBox(height: 16.h),

                          RichText(
                            textAlign: TextAlign.start,
                            text: TextSpan(
                              children: _buildRichDescription(item.description),
                            ),
                          ),

                          const Spacer(flex: 1),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<InlineSpan> _buildRichDescription(String rawText) {
    final lines = rawText.trim().split('\n');

    List<InlineSpan> spans = [];

    for (String line in lines) {
      if (line.trim().startsWith('*')) {
        final bulletText = line.trim().substring(1).trim();
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.top,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '• ',
                    style: TextStyle(fontSize: 12), // match size to your style
                  ),
                  Expanded(
                    child: Text(
                      bulletText,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w400,
                        fontSize: 12.sp,
                        color: const Color(0xFF6C6C6C),
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: '$line\n\n',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w400,
              fontSize: 12.sp,
              color: const Color(0xFF6C6C6C),
              height: 1.5,
            ),
          ),
        );
      }
    }

    return spans;
  }
}
