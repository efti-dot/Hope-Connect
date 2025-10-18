import 'package:flutter/material.dart';

class OnboardingClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height);

    path.lineTo(0, size.height * 0.75);

    path.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.85,
      size.width * 0.5,
      size.height * 0.85,
    );

    path.quadraticBezierTo(
      size.width * 0.85,
      size.height * 0.85,
      size.width,
      size.height * .95,
    );
    path.lineTo(size.width, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}


class OnboardingClipperTwo extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();

    // 1. Move to the starting point for the curve (left side)
    // The curve now starts lower on the left.
    path.lineTo(0, size.height * 0.95); // Start Y is now slightly lower than the end Y.

    // 2. Create a single, gentle CONVEX curve (Hill shape)
    // The control point is moved UP (closer to 0) to pull the center of the path up.
    path.quadraticBezierTo(
      size.width * 0.5,     // x: Control point remains in the middle of the width
      size.height * 0.7,   // y: Control point is much HIGHER, creating the hill peak
      size.width,           // x: End at the right edge
      size.height * 0.9,   // y: End point is slightly higher than the start, as the slope goes down
    );

    // 3. Complete the path
    path.lineTo(size.width, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class OnboardingClipperThree extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height);

    path.lineTo(0, size.height * 0.9);

    path.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.85,
      size.width * 0.5,
      size.height * 0.85,
    );

    path.quadraticBezierTo(
      size.width * 0.85,
      size.height * 0.85,
      size.width,
      size.height * .75,
    );
    path.lineTo(size.width, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}