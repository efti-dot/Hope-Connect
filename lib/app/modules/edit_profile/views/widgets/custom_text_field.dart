import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomTextField extends StatelessWidget {
  final String hintText;
  final IconData? prefixIcon;
  final TextEditingController controller;
  final bool readOnly;
  final VoidCallback? onTap;
  final FormFieldValidator<String>? validator;  // Optional validator property

  const CustomTextField({
    Key? key,
    required this.hintText,
    this.prefixIcon,
    required this.controller,
    this.readOnly = false,
    this.onTap,
    this.validator,  // Optional parameter
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextFormField(  // Changed from TextField to TextFormField
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      validator: validator,  // Attach the validator to TextFormField
      style: GoogleFonts.nunito(
        fontWeight: FontWeight.w400,
        fontSize: 16.sp,
        height: 1.6,
        color: Color(0xFF3B2E2A),
      ),
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: Color(0xFF0B0B0B)) : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: Color(0x0B054C80)),
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 12.w),
      ),
    );
  }
}
