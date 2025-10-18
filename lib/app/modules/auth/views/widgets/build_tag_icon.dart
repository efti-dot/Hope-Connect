import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget buildTagIcon(String imagePath) {

  return Container(
    width: 48.w,
    height: 42.h,
    padding: EdgeInsets.all(13.5.sp),
    decoration: BoxDecoration(
      color: Color(0xFFEEEDFF),
      borderRadius: BorderRadius.circular(10.r),
    ),
    child: Image.asset(imagePath, width: 30.w, height: 30.h,),
  );
}