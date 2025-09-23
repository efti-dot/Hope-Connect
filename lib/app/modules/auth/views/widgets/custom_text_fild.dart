import 'package:flutter/material.dart';

class CustomTextField extends StatefulWidget {
  final String label;
  final String hintText;
  final bool obscureText;
  final TextEditingController? controller;
  final Widget? suffixIcon;
  final FormFieldValidator<String>? validator;
  final TextInputAction textInputAction;
  final bool isPasswordField; // Added flag to determine if it's a password field

  const CustomTextField({
    Key? key,
    required this.label,
    required this.hintText,
    this.obscureText = false,
    this.isPasswordField = false, // Set this flag to true for password fields
    this.controller,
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
    _obscureText = widget.obscureText;
  }

  void _toggleObscureText() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          obscureText: _obscureText,  // Use the state variable for obscureText
          validator: widget.validator,
          textInputAction: widget.textInputAction,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            fontFamily: 'Inter',
            letterSpacing: 0,
            height: 1.0, // 100% line height
          ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            isDense: true, // reduces vertical space
            contentPadding: const EdgeInsets.symmetric(
              vertical: 14.0, // reduce vertical padding
              horizontal: 16.0,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20.0),
              borderSide: const BorderSide(
                color: Color(0xFFC0C0C0),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20.0),
              borderSide: const BorderSide(
                color: Color(0xFFC0C0C0),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20.0),
              borderSide: const BorderSide(
                color: Color(0xFF1A237E),
                width: 2.0,
              ),
            ),
            // Show the visibility icon only if it's a password field
            suffixIcon: widget.isPasswordField
                ? IconButton(
              icon: Icon(
                _obscureText ? Icons.visibility_off : Icons.visibility,
                color: Colors.grey,
              ),
              onPressed: _toggleObscureText,  // Toggle the obscureText state
            )
                : null,  // Don't show the suffix icon for non-password fields
          ),
        ),
      ],
    );
  }
}
