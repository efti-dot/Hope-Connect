import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class NotificationCard extends StatelessWidget {
  final String image; // ImageProvider to handle the image dynamically
  final String title;
  final String body;
  final String time;

  const NotificationCard({
    super.key,
    required this.image,
    required this.title,
    required this.body,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1.sw,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: Color(0xFFECECEC).withOpacity(.8),
        border: Border.all(color: Color(0xFF436191).withOpacity(0.6),width: 0.5),
        borderRadius: BorderRadius.circular(20.w),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20.h,),
          // Icon with a light blue background
          SizedBox(
            width: 40.w,
            height: 40.h,
            child: Image.asset(image, fit: BoxFit.fill,),
          ),

          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Expanded(
                      child: Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w500,
                          height: 1.8,
                          color: const Color(0xFF202325),
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    // Timestamp
                    Text(
                      time,
                      style: GoogleFonts.poppins(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF72777A),
                        height: 1.8
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                // Body text
                Text(
                  body,
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                    color: const Color(0xFF202325),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 20.h,),

        ],
      ),
    );
  }
}
