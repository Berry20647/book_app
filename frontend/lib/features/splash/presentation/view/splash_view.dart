import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/constant/app_colors.dart';
import '../../../../app/constant/app_text_styles.dart';
import '../../../../app/shared_pref/token_shared_pref.dart';
import '../../../../app/service_locator/service_locator.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});
  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    final tokenPref = sl<TokenSharedPref>();
    if (tokenPref.hasToken()) {
      context.go('/home');
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity, height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.greenGradient),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.menu_book_rounded, size: 100, color: AppColors.white).animate().scale(begin: const Offset(0.5, 0.5), end: const Offset(1.0, 1.0), duration: 800.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 24),
            Text('Book Store', style: AppTextStyles.headingLarge.copyWith(color: AppColors.white, fontSize: 36)).animate().fadeIn(duration: 800.ms, delay: 400.ms).slideY(begin: 0.3, end: 0),
            const SizedBox(height: 8),
            Text('Your reading companion', style: AppTextStyles.bodyLarge.copyWith(color: AppColors.white.withValues(alpha: 0.8))).animate().fadeIn(duration: 600.ms, delay: 800.ms),
          ],
        ),
      ),
    );
  }
}
