import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../app/constant/app_colors.dart';
import '../app/constant/app_strings.dart';
import '../app/constant/app_text_styles.dart';
import '../features/home/domain/entity/book_entity.dart';

class SensorService {
  StreamSubscription<AccelerometerEvent>? _subscription;
  DateTime _lastShakeTime = DateTime.now();
  static const double _shakeThreshold = 15.0;
  static const Duration _shakeCooldown = Duration(seconds: 2);

  bool _isLandscape = false;
  static const double _tiltThreshold = 5.0;
  DateTime _lastOrientationChange = DateTime.now();
  static const Duration _orientationCooldown = Duration(milliseconds: 500);

  void startListening(
    BuildContext context,
    List<BookEntity> books,
  ) {
    _subscription?.cancel();
    _subscription = accelerometerEventStream().listen((event) {
      final acceleration = sqrt(
        event.x * event.x + event.y * event.y + event.z * event.z,
      );

      // Shake detection for book surprise
      if (acceleration > _shakeThreshold) {
        final now = DateTime.now();
        if (now.difference(_lastShakeTime) > _shakeCooldown) {
          _lastShakeTime = now;
          _showShakeSurprise(context, books);
        }
      }

      // Auto screen rotation based on tilt
      _handleAutoRotation(event);
    });
  }

  void _handleAutoRotation(AccelerometerEvent event) {
    final now = DateTime.now();
    if (now.difference(_lastOrientationChange) < _orientationCooldown) return;

    // event.x > threshold means device is tilted sideways (landscape)
    // event.y > threshold means device is upright (portrait)
    final absX = event.x.abs();
    final absY = event.y.abs();

    if (absX > _tiltThreshold && absX > absY && !_isLandscape) {
      _isLandscape = true;
      _lastOrientationChange = now;
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else if (absY > _tiltThreshold && absY > absX && _isLandscape) {
      _isLandscape = false;
      _lastOrientationChange = now;
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    }
  }

  void stopListening() {
    _subscription?.cancel();
    _subscription = null;
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _isLandscape = false;
  }

  void _showShakeSurprise(
    BuildContext context,
    List<BookEntity> books,
  ) {
    if (books.isEmpty) return;

    final random = Random();
    final shuffled = List<BookEntity>.from(books)..shuffle(random);
    final selected = shuffled.take(3).toList();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.grey,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              AppStrings.shakeSurprise,
              style: AppTextStyles.headingSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Here are some books you might enjoy!',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.grey),
            ),
            const SizedBox(height: 16),
            ...selected.map(
              (book) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.lightGrey,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 55,
                      decoration: BoxDecoration(
                        color: AppColors.lightGreen.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.book,
                        color: AppColors.primaryGreen,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            book.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(book.author, style: AppTextStyles.bodySmall),
                        ],
                      ),
                    ),
                    Text(
                      'Rs. ${book.price.toStringAsFixed(0)}',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.primaryGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
