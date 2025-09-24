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
      title: "We'll Connect You to What You Need",
      description: "Easily search for food, shelter, medical, and other services near you—all in one place.",
      imagePath: ImagePath.onboardingImageOne,
    ),
    OnboardingItem(
      title: "Find the Right Help, Right Now",
      description: "Instantly find essential services when you need them most.",
      imagePath: ImagePath.onboardingImageTwo,
    ),
    OnboardingItem(
      title: "Your Guide to Local Services, Simplified",
      description: "Instantly find essential services when you need them most.",
      imagePath: ImagePath.onboardingImageThree,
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
      Get.offAllNamed(Routes.AUTH); // Change to your desired route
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