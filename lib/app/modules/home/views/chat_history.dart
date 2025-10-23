import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../routes/app_pages.dart';
import '../../auth/views/widgets/custom_button.dart';
import '../controllers/home_controller.dart';

class ChatHistory extends GetView<HomeController> {
  const ChatHistory({super.key});

  @override
  Widget build(BuildContext context) {
    // ✅ Fetch sessions after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.isLoggedIn.value) {
        controller.fetchPreviousSessions();
      }
    });

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(
          'History',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 18.sp,
          ),
        ),
        leading: InkWell(
          onTap: () => Get.back(),
          child: const Icon(Icons.arrow_back_ios_new),
        ),
        centerTitle: true,
      ),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Obx(() {
          // 🚫 If not logged in, show login prompt
          if (!controller.isLoggedIn.value) {
            return _buildLoginPrompt();
          }

          // ✅ Show history list when logged in
          return Container(
            padding: EdgeInsets.only(left: 25.w, top: 40.h, right: 25.w),
            color: AppColors.background,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Chats',
                      style: GoogleFonts.poppins(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF202325),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Get.back(),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),

                // New Chat Button
                InkWell(
                  onTap: () {
                    controller.startNewSession();
                    Get.back();
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 20.sp,
                          height: 20.sp,
                          child: Image.asset(ImagePath.msgIcon),
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          'New Chat',
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF202325),
                          ),
                        ),
                        const Spacer(),
                        Icon(Icons.navigate_next, size: 20.sp),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20.h),
                const Divider(height: 1, color: Color(0xFFE0E0E0)),
                SizedBox(height: 20.h),

                // Previous Chats List
                Text(
                  'Previous Chats',
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF72777A),
                  ),
                ),
                SizedBox(height: 10.h),

                Expanded(
                  child: Obx(
                        () => controller.chatSessions.isEmpty
                        ? Center(
                      child: Text(
                        'No previous chats found.',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          color: Colors.black54,
                        ),
                      ),
                    )
                        : ListView.builder(
                      itemCount: controller.chatSessions.length,
                      itemBuilder: (context, index) {
                        final session = controller.chatSessions[index];
                        return Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  controller.onSelectSession(session.id);
                                  Get.back();
                                },
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 10.h),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 20.sp,
                                        height: 20.sp,
                                        child: Image.asset(ImagePath.msgIcon),
                                      ),
                                      SizedBox(width: 5.w),
                                      Text(
                                        session.title.length > 15
                                            ? '${session.title.substring(0, 15)}...'
                                            : session.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w400,
                                          color: const Color(0xFF202325),
                                        ),
                                      ),
                                      const Spacer(),
                                      Icon(Icons.navigate_next, size: 20.sp),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () => _showDeleteMenu(context, session.id),
                              child: Icon(Icons.more_vert_outlined, size: 20.sp),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  /// 🚮 Delete menu bottom sheet
  void _showDeleteMenu(BuildContext context, String sessionId) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text('Delete Chat'),
            onTap: () {
              controller.deleteSession(sessionId);
              Get.back();
            },
          ),
        );
      },
    );
  }

  /// 🔒 Login prompt if user not logged in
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
              'Login Required',
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Please log in to view your chat history.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                color: Colors.black54,
              ),
            ),
            SizedBox(height: 24.h),
            SizedBox(
              width: 160.w,
              child: CustomButton(
                text: 'Login',
                onPressed: () => Get.offAllNamed(Routes.AUTH),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
