import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_constants.dart';

import '../../../routes/app_pages.dart';
import '../modle/onboarding_model.dart';


class OnboardingController extends GetxController {
  final RxInt currentPage = 0.obs;
  final PageController pageController = PageController();




  final List<OnboardingItem> onboardingItems = [
    OnboardingItem(
      title: "Connect to services when you need it.",
      description: "Easily search for food, shelter, and medical services near you—all in one place.",
      imagePath: ImagePath.onboardingImage,
    ),
    OnboardingItem(
      title: "We care about your safety and privacy!",
      description: '''This app does not collect personal information unless you choose to share it with us.
    *We Do Not track your location.
    *We do not share your data with the government, police, or immigration services.
    *You can use the app without logging in.''',
      imagePath: ImagePath.onboardingImage,
    ),
    OnboardingItem(
      title: "Your Guide to Local Services, Simplified",
      description: '''Find help your way. You can:
*See a list of all services near you
*Connect with a helper using ChatConnect
*Get emergency help fast''',
      imagePath: ImagePath.onboardingImage,
    ),
  ];

  void nextPage() {
    if (currentPage.value < onboardingItems.length - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // Navigate to next screen (e.g., login or home)
      Get.offAllNamed(Routes.LOGINREG); // Change to your desired route
    }
  }

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}