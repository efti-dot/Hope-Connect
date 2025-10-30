import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_colors.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_constants.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/custom_button.dart';
import 'package:hope_connect_ai_app/app/modules/home/controllers/home_controller.dart';
import 'package:hope_connect_ai_app/app/routes/app_pages.dart';

import '../../../../core/constants/api_class.dart';

class CustomDrawer extends GetView<HomeController> {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    controller.fetchPreviousSessions();
    return Drawer(
      child: Container(
        padding: EdgeInsets.only(left: 25.w, top: 40.h, right: 25.w),
        color: AppColors.background,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drawer Header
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
                  onPressed: () {
                    Get.back(); // Use Get.back() to close the drawer
                  },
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
                      'New Chat', // Limit to first 20 characters,
                      maxLines: 1, // Limit the text to 1 line
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF202325),
                      ),
                    ),
                    Spacer(),
                    SizedBox(
                      width: 20.sp,
                      height: 20.sp,
                      child: Icon(Icons.navigate_next),
                    ),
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
            //SizedBox(height: 10.h),
            Expanded(
              child: Obx(
                () => ListView.builder(
                  shrinkWrap: true,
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
                                    // Limit to first 20 characters,
                                    maxLines: 1, // Limit the text to 1 line
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFF202325),
                                    ),
                                  ),
                                  Spacer(),
                                  SizedBox(
                                    width: 20.sp,
                                    height: 20.sp,
                                    child: Icon(Icons.navigate_next),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () {},
                          child: Row(
                            children: [
                              SizedBox(width: 8.w),
                              InkWell(
                                onTap: () {
                                  _showDeleteMenu(context, session.id);
                                },
                                child: SizedBox(
                                  width: 20.sp,
                                  height: 20.sp,
                                  child: Icon(Icons.more_vert_outlined),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            // Display the user profile or login button dynamically
            Obx(() {
              if (controller.isLoggedIn.value) {
                return InkWell(
                  onTap: () {
                    Scaffold.of(context).closeDrawer();
                    Get.toNamed(Routes.EDIT_PROFILE);
                  },
                  child: SizedBox(
                    height: 50.h,
                    child: Row(
                      children: [
                        SizedBox(
                          height: 35.sp,
                          width: 35.sp,
                          child: CircleAvatar(
                            radius: 42.r,
                            backgroundColor: Colors.grey[300],
                            backgroundImage:
                                (controller
                                                .userProfileResponse
                                                .value
                                                ?.profilePicture !=
                                            null
                                        ? NetworkImage(
                                            '${ApiService.baseUrl}${controller.userProfileResponse.value!.profilePicture!}',
                                          )
                                        : AssetImage(ImagePath.placeHolder))
                                    as ImageProvider,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          controller.isLoggedIn.value
                              ? controller
                                        .userProfileResponse
                                        .value
                                        ?.name ??
                                    controller
                                        .userProfileResponse
                                        .value
                                        ?.email ??
                                    ''
                              : "Guest",
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w500,
                            fontSize: 16.sp,
                            color: Color(0xFF0B054C),
                            height: 1,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Icon(
                          Icons.keyboard_arrow_down,
                          color: Color(0xFF0B054C),
                        ),
                      ],
                    ),
                  ),
                );
              } else {
                return CustomButton(
                  text: 'Create Account',
                  onPressed: () {
                    Get.offAllNamed(Routes.AUTH);
                  },
                );
              }
            }),
            SizedBox(height: 26.h),
          ],
        ),
      ),
    );
  }

  // Function to show the bottom sheet with delete option
  void _showDeleteMenu(BuildContext context, String sessionId) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      isScrollControlled: true, // Controls the height of the bottom sheet
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Delete option
              ListTile(
                leading: Icon(Icons.delete, color: Colors.red),
                title: Text('Delete Chat'),
                onTap: () {
                  controller.deleteSession(sessionId); // Call the delete method
                  Get.back(); // Close the bottom sheet
                },
              ),
              // Cancel option
              /*ListTile(
                leading: Icon(Icons.cancel, color: Colors.grey),
                title: Text('Cancel'),
                onTap: () {
                  Get.back(); // Close the bottom sheet
                },
              ),*/
            ],
          ),
        );
      },
    );
  }
}
