import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_colors.dart';
import 'package:hope_connect_ai_app/app/routes/app_pages.dart';
import '../../../core/constants/api_class.dart';
import '../controllers/edit_profile_controller.dart';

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
          // ✅ Check login status
          if (!controller.isLoggedIn.value) {
            return _buildLoginPrompt();
          }

          // ✅ Show loading while fetching profile data
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = controller.userProfileResponse.value;

          // ✅ Show user profile info
          return Center(
            child: Column(
              children: [
                const SizedBox(height: 20),
                CircleAvatar(
                  radius: 45,
                  backgroundColor: Colors.grey[300],
                  backgroundImage: user?.profilePicture != null
                      ? NetworkImage(
                    '${ApiService.baseUrl}${user!.profilePicture!}',
                  )
                      : const AssetImage('assets/images/profile_pic.png')
                  as ImageProvider,
                ),
                const SizedBox(height: 12),

                // Name
                Text(
                  user?.name ?? 'No name set',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),

                // Email
                Text(
                  user?.email ?? 'No email set',
                  style: const TextStyle(color: Colors.black54),
                ),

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
                /*ProfileActionButton(
                  icon: Icons.lock_outline,
                  label: 'Change Password',
                  onTap: () {},
                ),*/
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

  /// If user not logged in
  Widget _buildLoginPrompt() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 60.sp, color: Colors.grey[600]),
            SizedBox(height: 20.h),
            Text(
              'You are not logged in',
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Please log in to view and manage your profile.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                color: Colors.black54,
              ),
            ),
            SizedBox(height: 24.h),
            SizedBox(
              width: 160.w,
              child: ElevatedButton(
                onPressed: () => Get.offAllNamed(Routes.AUTH),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                child: Text(
                  'Login',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16.sp,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isLogout;
  final VoidCallback onTap;

  const ProfileActionButton({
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
        ),
        child: Row(
          children: [
            const SizedBox(width: 16),
            Icon(icon, color: isLogout ? Colors.red : Colors.black87),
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
