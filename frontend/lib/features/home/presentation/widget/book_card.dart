import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../app/constant/app_colors.dart';
import '../../../../app/constant/app_text_styles.dart';
import '../../domain/entity/book_entity.dart';

class BookCard extends StatelessWidget {
  final BookEntity book;
  final VoidCallback? onTap;
  final bool isHorizontal;

  const BookCard({
    super.key,
    required this.book,
    this.onTap,
    this.isHorizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isHorizontal) return _buildHorizontalCard();
    return _buildVerticalCard();
  }

  Widget _buildHorizontalCard() {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: book.hasCover
                  ? CachedNetworkImage(
                      imageUrl: book.coverUrl,
                      height: 160,
                      width: 140,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: 160,
                        width: 140,
                        color: AppColors.lightGrey,
                        child: const Center(child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryGreen)),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 160,
                        width: 140,
                        color: AppColors.lightGreen.withValues(alpha: 0.2),
                        child: const Icon(Icons.menu_book, size: 40, color: AppColors.primaryGreen),
                      ),
                    )
                  : Container(
                      height: 160,
                      width: 140,
                      decoration: BoxDecoration(
                        color: AppColors.lightGreen.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.menu_book, size: 40, color: AppColors.primaryGreen),
                    ),
            ),
            const SizedBox(height: 8),
            Text(
              book.title,
              style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600, color: AppColors.darkText),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              book.author,
              style: AppTextStyles.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideX(begin: 0.1, end: 0);
  }

  Widget _buildVerticalCard() {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: book.hasCover
                    ? CachedNetworkImage(
                        imageUrl: book.coverUrl,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: AppColors.lightGrey,
                          child: const Center(child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryGreen)),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppColors.lightGreen.withValues(alpha: 0.2),
                          child: const Icon(Icons.menu_book, size: 40, color: AppColors.primaryGreen),
                        ),
                      )
                    : Container(
                        color: AppColors.lightGreen.withValues(alpha: 0.2),
                        child: const Center(child: Icon(Icons.menu_book, size: 40, color: AppColors.primaryGreen)),
                      ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600, color: AppColors.darkText),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book.author,
                      style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Rs. ${book.price.toStringAsFixed(0)}',
                          style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold, color: AppColors.primaryGreen),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.star, size: 14, color: AppColors.starYellow),
                            const SizedBox(width: 2),
                            Text(book.rating.toStringAsFixed(1), style: AppTextStyles.bodySmall.copyWith(fontSize: 11)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
