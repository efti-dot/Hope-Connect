import 'package:flutter/material.dart';

import '../constants/app_colors.dart';


class AppTheme {
  static ThemeData lightTheme = ThemeData(
    primaryColor: AppColors.primary,
    scaffoldBackgroundColor: AppColors.background,
    textTheme: TextTheme(
      bodyMedium: TextStyle(color: AppColors.text),
    ),
  );

}
