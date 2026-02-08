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
              style: TextStyle(fontSize: 15.sp),
              decoration: InputDecoration(
                hintText: 'Type your message...',
                hintStyle: TextStyle(fontSize: 15.sp),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25.r),
                  borderSide: BorderSide(
                    color: AppColors.buttonColor,
                    width: 1.5.sp,
                  ),
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 20.w,
                  vertical: 14.h,
                ),
              ),
              onSubmitted: (_) => onSubmitted(),
            ),
          ),
          SizedBox(width: 10.w),
          InkWell(
            onTap: onSubmitted,
            child: Container(
              width: 52.sp,
              height: 52.sp,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.background
              ),
              child: Center(
                child: Image.asset(
                  ImagePath.sendIcon,
                  width: 24.sp,
                  height: 24.sp,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
