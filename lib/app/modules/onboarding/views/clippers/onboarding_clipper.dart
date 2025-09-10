import 'package:flutter/material.dart';

class OnboardingClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height - size.height*.25);

    // Gentler circular arc
    path.quadraticBezierTo(
      size.width / 2, size.height, // control point closer
      size.width, size.height - size.height*.1,     // end point higher
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}