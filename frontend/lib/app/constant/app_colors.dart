import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color lightGreen = Color(0xFF81C784);
  static const Color white = Color(0xFFFFFFFF);
  static const Color darkText = Color(0xFF1A1A1A);
  static const Color grey = Color(0xFF9E9E9E);
  static const Color lightGrey = Color(0xFFF5F5F5);
  static const Color error = Color(0xFFD32F2F);
  static const Color starYellow = Color(0xFFFFC107);

  static const LinearGradient greenGradient = LinearGradient(
    colors: [primaryGreen, lightGreen],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
