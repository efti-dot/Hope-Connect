import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final bool isFilled; // true = filled (dark bg), false = outlined
  final VoidCallback onPressed;

  const CustomButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.isFilled = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: isFilled ? const Color(0xFFE8B85C) : const Color(0xFFE8B85C),
          foregroundColor: isFilled ? Colors.white : const Color(0xFF0A0047),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(40),
            side: BorderSide(
              color: const Color(0xFFE8B85C),
              width: isFilled ? 0 : 1,
            ),
          ),
          elevation: 0,
        ),
        onPressed: onPressed,
        child: Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
