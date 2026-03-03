import 'package:flutter/material.dart';
import '../../../app/constant/app_colors.dart';

void showMySnackBar(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isError ? AppColors.error : AppColors.primaryGreen,
      duration: const Duration(seconds: 2),
    ),
  );
}
