import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_constants.dart';

class InitialChatOptionsView extends StatelessWidget {
  final Function(String) onSelect;

  const InitialChatOptionsView({super.key, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final List<String> prompts = [
      'I burned my hand, what should I do?',
      'How to treat a sprained ankle?',
      'First aid for fractures',
    ];

    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(ImagePath.chatBotIcon, width: 120.sp, height: 120.sp),
            SizedBox(height: 20.h),
            Text(
              'How can I help you?',
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF202325),
              ),
            ),
            SizedBox(height: 20.h),
            ...prompts
                .map(
                  (prompt) => Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    child: OutlinedButton(
                      onPressed: () => onSelect(prompt),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: 24.w,
                          vertical: 12.h,
                        ),
                        backgroundColor: Colors.white,
                        side: BorderSide(color: const Color(0xFF72777A).withValues(alpha: 0.1)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          //Image.asset(icon),
                          Text(
                            prompt,
                            style: GoogleFonts.poppins(
                              fontSize: 14.sp,
                              color: const Color(0xFF202325),
                            ),
                          ),
                        ],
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
