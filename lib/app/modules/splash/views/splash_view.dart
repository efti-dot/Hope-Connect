import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_constants.dart';

import '../../../core/services/in_app_update.dart';
import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    print('view loaded successfully');

    return Scaffold(
      body: Obx(() {
        // Show update dialogs when needed
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (controller.showUpdateDialog.value &&
              controller.updateInfo.value != null) {
            final info = controller.updateInfo.value!;

            if (info.isUpdateRequired) {
              _showForceUpdateDialog(context, info);
            } else if (info.isUpdateAvailable) {
              _showOptionalUpdateDialog(context, info);
            }

            // Reset flag to prevent multiple dialogs
            controller.showUpdateDialog.value = false;
          }
        });

        return Container(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          decoration: BoxDecoration(
            color: Color(0xFF1C355E),
          ),
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.max,
              children: [
                Spacer(flex: 2),
                Text(
                  'NHA Mobile Connect',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 36.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 4.sp,
                    color: Colors.white,
                  ),
                ),
                Spacer(flex: 1),
                SizedBox(
                  width: 150.sp,
                  height: 150.sp,
                  child: Image.asset(ImagePath.appIcon),
                ),
                SizedBox(height: 20.h),
                Text(
                  'Connecting you to the help you need',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 20.sp,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),

                // Show loading indicator when initializing or checking for updates
                if (controller.isInitializing.value || controller.isCheckingUpdate.value) ...[
                  SizedBox(height: 30.h),
                  Column(
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                        strokeWidth: 2,
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        controller.isInitializing.value 
                            ? 'Initializing...' 
                            : 'Checking for updates...',
                        style: GoogleFonts.poppins(
                          fontSize: 12.sp,
                          color: Colors.white70,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ],

                Spacer(flex: 3),
              ],
            ),
          ),
        );
      }),
    );
  }

  /// Show optional update dialog
  void _showOptionalUpdateDialog(
      BuildContext context,
      UpdateInfo updateInfo,
      ) {
    InAppUpdateService.showUpdateDialog(
      context,
      updateInfo,
      onUpdate: () {
        debugPrint('✅ User chose to update');
        InAppUpdateService.launchUpdateUrl(updateInfo.updateUrl);
      },
      onLater: () {
        debugPrint('⏭️ User chose update later');
        controller.onUpdateLater();
      },
    );
  }

  /// Show force update dialog (blocking)
  void _showForceUpdateDialog(
      BuildContext context,
      UpdateInfo updateInfo,
      ) {
    InAppUpdateService.forceUpdate(context, updateInfo);
  }
}