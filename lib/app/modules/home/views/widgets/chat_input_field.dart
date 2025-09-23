import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_colors.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_constants.dart';

class ChatInputField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSubmitted;

  const ChatInputField({
    super.key,
    required this.controller,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'Type your message...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25.w),
                  borderSide: BorderSide(
                    color: AppColors.buttonColor,
                    width: 1.5.sp,
                  ),
                ),
                //filled: true,
                //fillColor: const Color(0xFFF5F4FF),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 20.w,
                  vertical: 10.h,
                ),
              ),
              onSubmitted: (_) => onSubmitted(),
            ),
          ),
          SizedBox(width: 10.w),
          InkWell(
            onTap: onSubmitted,
            child: Container(
              width: 50.w,
              height: 50.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.background
              ),
              child: Image.asset(ImagePath.sendIcon, width: 24.w, height: 24.h),
            ),
          ),
        ],
      ),
    );
  }
}
