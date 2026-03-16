import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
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
                SizedBox(height: 20.h),
                CircleAvatar(
                  radius: 50.sp,
                  backgroundColor: Colors.grey[300],
                  backgroundImage: user?.profilePicture != null
                      ? NetworkImage(
                    '${ApiService.baseUrl}${user!.profilePicture!}',
                  )
                      : const AssetImage('assets/images/profile_pic.png')
                  as ImageProvider,
                ),
                SizedBox(height: 12.h),

                // Name
                Text(
                  user?.name ?? 'No name set',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18.sp,
                  ),
                ),

                // Email
                Text(
                  user?.email ?? 'No email set',
                  style: TextStyle(color: Colors.black54, fontSize: 14.sp),
                ),

                SizedBox(height: 20.h),

                // AI Data Consent Toggle
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AI Data Sharing',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14.sp,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Allow AI to process your data for better assistance',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Obx(() => Switch(
                        value: controller.aiDataConsent.value,
                        onChanged: (value) async {
                          controller.aiDataConsent.value = value;
                          // Save to local storage directly
                          final box = GetStorage();
                          box.write('ai_data_consent', value);
                        },
                      )),
                    ],
                  ),
                ),

                SizedBox(height: 12.h),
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
                  icon: Icons.logout,
                  label: 'Logout',
                  isLogout: true,
                  onTap: () => controller.logOut(),
                ),
                ProfileActionButton(
                  icon: Icons.delete_outline,
                  label: 'Delete Profile',
                  isLogout: true,
                  onTap: () => _showDeleteProfileDialog(context),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  /// ✅ Show delete profile confirmation dialog
  void _showDeleteProfileDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: Text(
          'Delete Profile',
          style: GoogleFonts.poppins(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: Colors.red,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to delete your profile?',
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '⚠️ Warning:',
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.red[700],
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    '• Your account will be permanently deleted\n• All your data will be erased\n• This action cannot be undone',
                    style: GoogleFonts.poppins(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.red[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deleteAccount();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
            ),
            child: Obx(() => controller.isLoading.value
                ? SizedBox(
                    width: 20.sp,
                    height: 20.sp,
                    child: const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    'Delete',
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  )),
          ),
        ],
      ),
    );
  }

  /// If user not logged in
  Widget _buildLoginPrompt() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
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
      margin: EdgeInsets.symmetric(horizontal: 24.w, vertical: 6.h),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          elevation: 0,
          padding: EdgeInsets.symmetric(vertical: 16.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        child: Row(
          children: [
            SizedBox(width: 16.w),
            Icon(icon, color: isLogout ? Colors.red : Colors.black87, size: 22.sp),
            SizedBox(width: 16.w),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isLogout ? Colors.red : Colors.black87,
                  fontSize: 15.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
