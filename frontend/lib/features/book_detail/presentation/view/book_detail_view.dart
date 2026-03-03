import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/constant/app_colors.dart';
import '../../../../app/constant/app_strings.dart';
import '../../../../app/constant/app_text_styles.dart';
import '../../../cart/presentation/view_model/cart_view_model/cart_view_model.dart';
import '../../../home/domain/entity/book_entity.dart';
import '../../../home/presentation/widget/book_card.dart';
import '../../../profile/presentation/view_model/profile_view_model/profile_view_model.dart';
import '../view_model/book_detail_view_model/book_detail_view_model.dart';

class BookDetailView extends StatelessWidget {
  final BookEntity? book;
  final String? bookId;

  const BookDetailView({super.key, this.book, this.bookId});

  @override
  Widget build(BuildContext context) {
    return ScaffoldMessenger(
      child: Scaffold(
        backgroundColor: AppColors.lightGrey,
        body: BlocBuilder<BookDetailViewModel, BookDetailState>(
        builder: (context, state) {
          if (state is BookDetailLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primaryGreen));
          }
          if (state is BookDetailError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(state.message, style: AppTextStyles.bodyMedium),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: () => context.pop(), child: const Text('Go Back')),
                ],
              ),
            );
          }
          if (state is BookDetailLoaded) {
            return _buildContent(context, state.book, state.similarBooks);
          }
          return const SizedBox.shrink();
        },
      ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, BookEntity book,
      List<BookEntity> similarBooks) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 300,
          pinned: true,
          backgroundColor: AppColors.primaryGreen,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.white),
            onPressed: () => context.pop(),
          ),
          actions: [
            BlocBuilder<ProfileViewModel, ProfileState>(
              builder: (context, state) {
                bool isWishlisted = false;
                if (state is ProfileLoaded) {
                  isWishlisted = state.wishlist.any((b) => b.id == book.id);
                }
                return IconButton(
                  icon: Icon(isWishlisted ? Icons.favorite : Icons.favorite_border, color: AppColors.white),
                  onPressed: () {
                    context.read<ProfileViewModel>().add(ProfileWishlistToggled(book));
                    final messenger = ScaffoldMessenger.of(context);
                    messenger.clearSnackBars();
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(isWishlisted ? 'Removed from wishlist' : 'Added to wishlist'),
                        backgroundColor: AppColors.primaryGreen,
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                );
              },
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: book.hasCover
                ? CachedNetworkImage(
                    imageUrl: book.coverUrlLarge,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: AppColors.lightGreen.withValues(alpha: 0.3),
                      child: const Center(child: CircularProgressIndicator(color: AppColors.white)),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: AppColors.lightGreen.withValues(alpha: 0.3),
                      child: const Icon(Icons.menu_book, size: 80, color: AppColors.white),
                    ),
                  )
                : Container(
                    decoration: BoxDecoration(gradient: AppColors.greenGradient),
                    child: const Icon(Icons.menu_book, size: 80, color: AppColors.white),
                  ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(book.title, style: AppTextStyles.headingMedium).animate().fadeIn(duration: 300.ms),
                const SizedBox(height: 8),
                Text('by ${book.author}', style: AppTextStyles.bodyLarge.copyWith(color: AppColors.grey)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: AppColors.primaryGreen.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
                      child: Text(book.category, style: AppTextStyles.bodySmall.copyWith(color: AppColors.primaryGreen, fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(width: 12),
                    Row(
                      children: [
                        const Icon(Icons.star, color: AppColors.starYellow, size: 20),
                        const SizedBox(width: 4),
                        Text(book.rating.toStringAsFixed(1), style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                      ],
                    ),
                    if (book.firstPublishYear != null) ...[
                      const SizedBox(width: 12),
                      Text('Published ${book.firstPublishYear}', style: AppTextStyles.bodySmall),
                    ],
                  ],
                ),
                const SizedBox(height: 24),
                Text('Rs. ${book.price.toStringAsFixed(0)}', style: AppTextStyles.headingLarge.copyWith(color: AppColors.primaryGreen)),
                const SizedBox(height: 24),
                if (book.description != null && book.description!.isNotEmpty) ...[
                  Text('Description', style: AppTextStyles.headingSmall),
                  const SizedBox(height: 8),
                  Text(book.description!, style: AppTextStyles.bodyMedium.copyWith(height: 1.6)),
                  const SizedBox(height: 24),
                ],
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          context.read<CartViewModel>().add(CartItemAdded(book));
                          final messenger = ScaffoldMessenger.of(context);
                          messenger.clearSnackBars();
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text('${book.title} added to cart'),
                              backgroundColor: AppColors.primaryGreen,
                              behavior: SnackBarBehavior.floating,
                              duration: const Duration(seconds: 2),
                              action: SnackBarAction(label: 'VIEW CART', textColor: AppColors.white, onPressed: () => context.go('/cart')),
                            ),
                          );
                        },
                        icon: const Icon(Icons.shopping_cart, color: AppColors.white),
                        label: Text(AppStrings.addToCart, style: AppTextStyles.buttonText),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    BlocBuilder<ProfileViewModel, ProfileState>(
                      builder: (context, state) {
                        bool isWishlisted = false;
                        if (state is ProfileLoaded) {
                          isWishlisted = state.wishlist.any((b) => b.id == book.id);
                        }
                        return OutlinedButton(
                          onPressed: () {
                            context.read<ProfileViewModel>().add(ProfileWishlistToggled(book));
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                            side: const BorderSide(color: AppColors.primaryGreen),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Icon(isWishlisted ? Icons.favorite : Icons.favorite_border, color: AppColors.primaryGreen),
                        );
                      },
                    ),
                  ],
                ).animate().fadeIn(duration: 300.ms, delay: 200.ms),
                if (similarBooks.isNotEmpty) ...[
                  const SizedBox(height: 32),
                  Text(AppStrings.similarBooks, style: AppTextStyles.headingSmall),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 220,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: similarBooks.length,
                      itemBuilder: (context, index) {
                        final similar = similarBooks[index];
                        return BookCard(
                          book: similar,
                          isHorizontal: true,
                          onTap: () => context.go('/home/book-detail', extra: similar),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
