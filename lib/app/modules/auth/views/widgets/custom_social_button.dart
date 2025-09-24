import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget buildSocialButton(String assetPath) {
  return Container(
    padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 20.w),
    decoration: BoxDecoration(
      color: Color(0xFFECECEC),
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Center(
      child: Image.asset(
        assetPath,
        height: 24,
      ),
    ),
  );
}