// lib/app/modules/home/widgets/custom_drawer.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/modules/home/controllers/home_controller.dart';
import 'package:hope_connect_ai_app/app/routes/app_pages.dart';

class CustomDrawer extends GetView<HomeController> {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        padding: EdgeInsets.only(left: 25.w, top: 40.h, right: 25.w),
        color: Colors.white,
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
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F4FF),
                  borderRadius: BorderRadius.circular(12.w),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.add, color: Color(0xFF2E8B57)),
                    SizedBox(width: 12.w),
                    Text(
                      'New Chat',
                      style: GoogleFonts.poppins(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2E8B57),
                      ),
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
            SizedBox(height: 10.h),
            Expanded(
              child: Obx(() => ListView.builder(
                shrinkWrap: true,
                itemCount: controller.chatSessions.length,
                itemBuilder: (context, index) {
                  final session = controller.chatSessions[index];
                  return InkWell(
                    onTap: () {
                      controller.onSelectSession(session);
                      Get.back();
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      child: Text(
                        session.title,
                        style: GoogleFonts.poppins(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF202325),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  );
                },
              )),
            ),
            InkWell(
              onTap: (){
                Get.toNamed(Routes.EDIT_PROFILE);
              },
              child: SizedBox(
                height: 50.h,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16.r,
                      backgroundImage: 'driver?.profilePicture' != null
                          ? NetworkImage('https://cdn-icons-png.flaticon.com/512/1077/1077114.png' ?? "")
                          : const NetworkImage(
                        'https://cdn-icons-png.flaticon.com/512/1077/1077114.png',
                      )
                      as ImageProvider,
                    ),
                    SizedBox(width: 10.w,),
                    Text('Profile Name', style: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 16.sp, color: Color(0xFF0B054C), height: 1),),
                    SizedBox(width: 12.w,),
                    Icon(Icons.keyboard_arrow_down, color: Color(0xFF0B054C) ,)
                  ],
                ),
              ),
            ),
            SizedBox(height: 26.h,),
          ],
        ),
      ),
    );
  }
}