import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../../../app/constant/app_colors.dart';
import '../../../../app/constant/app_strings.dart';
import '../../../../app/constant/app_text_styles.dart';
import '../view_model/home_view_model/home_view_model.dart';
import '../widget/book_card.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  String _userName = 'Reader';
  final List<String> _categories = ['Biography', 'Comics', 'Fiction', 'Mystery', 'Anime'];

  @override
  void initState() {
    super.initState();
    _loadUserName();
    context.read<HomeViewModel>().add(HomeLoadRequested());
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    final authJson = prefs.getString('user_data');
    if (authJson != null) {
      final auth = jsonDecode(authJson);
      setState(() => _userName = auth['name'] ?? 'Reader');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primaryGreen,
          onRefresh: () async { context.read<HomeViewModel>().add(HomeLoadRequested()); },
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [Expanded(child: Text('Good Morning, $_userName \u{1F44B}', style: AppTextStyles.headingSmall))]),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: () => context.go('/home/search'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.lightGreen.withValues(alpha: 0.5))),
                          child: Row(children: [const Icon(Icons.search, color: AppColors.primaryGreen), const SizedBox(width: 8), Text(AppStrings.searchBooks, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.grey))]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: BlocBuilder<HomeViewModel, HomeState>(
                  builder: (context, state) {
                    String selectedCategory = 'Fiction';
                    if (state is HomeLoaded) selectedCategory = state.selectedCategory;
                    return SizedBox(
                      height: 42,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: _categories.length,
                        itemBuilder: (context, index) {
                          final category = _categories[index];
                          final isSelected = category == selectedCategory;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(category), selected: isSelected, selectedColor: AppColors.primaryGreen, backgroundColor: AppColors.white,
                              labelStyle: AppTextStyles.bodySmall.copyWith(color: isSelected ? AppColors.white : AppColors.darkText),
                              side: BorderSide(color: isSelected ? AppColors.primaryGreen : AppColors.grey.withValues(alpha: 0.3)),
                              onSelected: (_) { context.read<HomeViewModel>().add(HomeCategoryChanged(category)); },
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
              SliverToBoxAdapter(
                child: BlocBuilder<HomeViewModel, HomeState>(
                  builder: (context, state) {
                    if (state is HomeLoading) return const Center(child: Padding(padding: EdgeInsets.all(48), child: CircularProgressIndicator(color: AppColors.primaryGreen)));
                    if (state is HomeError) return Center(child: Padding(padding: const EdgeInsets.all(48), child: Column(children: [const Icon(Icons.error_outline, size: 48, color: AppColors.error), const SizedBox(height: 8), Text(state.message, style: AppTextStyles.bodyMedium), const SizedBox(height: 12), ElevatedButton(onPressed: () { context.read<HomeViewModel>().add(HomeLoadRequested()); }, child: const Text('Retry'))])));
                    if (state is HomeLoaded) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(AppStrings.recommendedForYou, style: AppTextStyles.headingSmall)),
                          const SizedBox(height: 12),
                          SizedBox(height: 220, child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: state.recommended.length, itemBuilder: (context, index) { final book = state.recommended[index]; return BookCard(book: book, isHorizontal: true, onTap: () => context.go('/home/book-detail', extra: book)); })),
                          const SizedBox(height: 24),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(AppStrings.popularThisWeek, style: AppTextStyles.headingSmall)),
                          const SizedBox(height: 12),
                          if (state.isLoadingCategory) const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator(color: AppColors.primaryGreen)))
                          else _buildBookGrid(context, state),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBookGrid(BuildContext context, HomeLoaded state) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth > 600 ? 3 : 2;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: crossAxisCount, childAspectRatio: 0.65, crossAxisSpacing: 12, mainAxisSpacing: 12),
        itemCount: state.categoryBooks.length,
        itemBuilder: (context, index) {
          final book = state.categoryBooks[index];
          return BookCard(book: book, onTap: () => context.go('/home/book-detail', extra: book)).animate().fadeIn(duration: 300.ms, delay: Duration(milliseconds: index * 50));
        },
      ),
    );
  }
}
