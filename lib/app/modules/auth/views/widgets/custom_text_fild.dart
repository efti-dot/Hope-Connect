import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_colors.dart';

class CustomTextField extends StatefulWidget {
  final String label;
  final String hintText;
  final bool obscureText;
  final TextEditingController? controller;
  final Widget? prefixIcon; // <--- ADDED prefixIcon parameter
  final Widget? suffixIcon;
  final FormFieldValidator<String>? validator;
  final TextInputAction textInputAction;
  final bool isPasswordField;

  const CustomTextField({
    Key? key,
    required this.label,
    required this.hintText,
    this.obscureText = false,
    this.isPasswordField = false,
    this.controller,
    this.prefixIcon, // <--- ADDED prefixIcon to constructor
    this.suffixIcon,
    this.validator,
    this.textInputAction = TextInputAction.done,
  }) : super(key: key);

  @override
  _CustomTextFieldState createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    // Initialize _obscureText to true if it is explicitly a password field
    _obscureText = widget.isPasswordField ? true : widget.obscureText;
  }

  void _toggleObscureText() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  // Helper method to get the correct suffix icon
  Widget? _getSuffixIcon() {
    if (widget.isPasswordField) {
      // If it's a password field, always use the internal toggle icon
      return IconButton(
        icon: Icon(
          _obscureText ? Icons.visibility_off : Icons.visibility,
          color: Colors.grey,
        ),
        onPressed: _toggleObscureText,
      );
    }
    // Otherwise, use the user-provided suffixIcon (which can be null)
    return widget.suffixIcon;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /*Text(
            widget.label,
            style: GoogleFonts.poppins(
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
              height: 1.6,
              color: const Color(0xFF6C6C6C),
            )
        ),
        const SizedBox(height: 8),*/
        TextFormField(
          controller: widget.controller,
          // Use the state variable for obscureText, which is controlled by the toggle
          obscureText: _obscureText,
          validator: widget.validator,
          textInputAction: widget.textInputAction,
          style: GoogleFonts.inter(
              fontWeight: FontWeight.w400,
              fontSize: 12.sp,
              color: const Color(0xFF686F80)
          ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            isDense: true,
            filled: true,                          // ✅ enable background fill
            fillColor: Colors.white,              // ✅ set background color to white
            contentPadding: const EdgeInsets.symmetric(
              vertical: 14.0,
              horizontal: 30.0,
            ),
            // Use the new prefixIcon parameter
            prefixIcon: widget.prefixIcon != null
                ? Padding(
              padding: EdgeInsets.only(right: 12.w, left: 12.w),
              child: widget.prefixIcon,
            )
                : null,
            prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0), // Reduces padding around prefix icon
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20.0),
              borderSide: const BorderSide(
                  color: Color(0xFFE2E8F0),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20.0),
              borderSide: const BorderSide(
                color: Color(0xFFE2E8F0),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20.0),
              borderSide: const BorderSide(
                color: AppColors.textFieldBorder,
                width: 2.0,
              ),
            ),
            // Use the unified suffix icon helper
            suffixIcon: _getSuffixIcon(),
          ),
        ),
      ],
    );
  }
}
