import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_colors.dart';
import 'package:hope_connect_ai_app/app/routes/app_pages.dart';
import '../controllers/edit_profile_controller.dart';
import 'edit_profile_view.dart';

class ProfileScreen extends GetView<EditProfileController> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F1E8),
      appBar: AppBar(
        leading: InkWell(
          onTap: () => Get.back(),
          child: const Icon(Icons.arrow_back_ios_new),
        ),
        backgroundColor: AppColors.background,
        centerTitle: true,
        title: Text(
          'Profile',
          style: GoogleFonts.poppins(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          // ✅ Show loading while fetching user data
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // ✅ Show profile data once loaded
          return Center(
            child: Column(
              children: [
                const SizedBox(height: 20),
                const CircleAvatar(
                  radius: 45,
                  backgroundImage: AssetImage('assets/images/profile_pic.png'),
                ),
                const SizedBox(height: 12),

                // Name
                Obx(() => Text(
                  controller.userProfileResponse.value?.name ??
                      'No name set',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                )),

                // Email
                Obx(() => Text(
                  controller.userProfileResponse.value?.email ??
                      'No email set',
                  style: const TextStyle(
                    color: Colors.black54,
                  ),
                )),

                const SizedBox(height: 20),

                ProfileActionButton(
                  icon: Icons.edit,
                  label: 'Edit profile information',
                  onTap: () => Get.toNamed(Routes.EDIT_PROFILE),
                ),
                ProfileActionButton(
                  icon: Icons.location_on_outlined,
                  label: 'Saved Locations',
                  onTap: () => Get.toNamed(Routes.SAVEDLOCATION),
                ),
                ProfileActionButton(
                  icon: Icons.lock_outline,
                  label: 'Change Password',
                  onTap: () {},
                ),
                ProfileActionButton(
                  icon: Icons.logout,
                  label: 'Logout',
                  isLogout: true,
                  onTap: () => controller.logOut(),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}


class ProfileActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isLogout;
  VoidCallback onTap;

  ProfileActionButton({
    super.key,
    required this.icon,
    required this.label,
    this.isLogout = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          side: BorderSide.none,
        ),
        child: Row(
          children: [
            const SizedBox(width: 16),
            Icon(
              icon,
              color: isLogout ? Colors.red : Colors.black87,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isLogout ? Colors.red : Colors.black87,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
