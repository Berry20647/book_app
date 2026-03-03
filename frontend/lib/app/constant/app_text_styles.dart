import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle headingLarge = GoogleFonts.montserrat(
    fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.darkText,
  );
  static TextStyle headingMedium = GoogleFonts.montserrat(
    fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.darkText,
  );
  static TextStyle headingSmall = GoogleFonts.montserrat(
    fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.darkText,
  );
  static TextStyle bodyLarge = GoogleFonts.openSans(
    fontSize: 16, color: AppColors.darkText,
  );
  static TextStyle bodyMedium = GoogleFonts.openSans(
    fontSize: 14, color: AppColors.darkText,
  );
  static TextStyle bodySmall = GoogleFonts.openSans(
    fontSize: 12, color: AppColors.grey,
  );
  static TextStyle buttonText = GoogleFonts.montserrat(
    fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.white,
  );
  static TextStyle linkText = GoogleFonts.openSans(
    fontSize: 14, color: AppColors.primaryGreen, fontWeight: FontWeight.w600,
  );
}
