import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../app/constant/app_colors.dart';
import '../../../../app/constant/app_strings.dart';
import '../../../../app/constant/app_text_styles.dart';
import '../../../home/presentation/widget/book_card.dart';
import '../view_model/search_view_model/search_view_model.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});
  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() { super.initState(); _focusNode.requestFocus(); }

  @override
  void dispose() { _searchController.dispose(); _focusNode.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth > 600 ? 3 : 2;
    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      appBar: AppBar(
        backgroundColor: AppColors.white, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.darkText), onPressed: () => context.pop()),
        title: TextField(
          controller: _searchController, focusNode: _focusNode,
          onChanged: (value) { context.read<SearchViewModel>().add(SearchQueryChanged(value)); },
          onSubmitted: (value) { context.read<SearchViewModel>().add(SearchSubmitted(value)); },
          decoration: InputDecoration(hintText: AppStrings.searchBooks, hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.grey), border: InputBorder.none,
            suffixIcon: _searchController.text.isNotEmpty ? IconButton(icon: const Icon(Icons.clear, color: AppColors.grey), onPressed: () { _searchController.clear(); context.read<SearchViewModel>().add(SearchCleared()); }) : null),
          style: AppTextStyles.bodyMedium,
        ),
      ),
      body: BlocBuilder<SearchViewModel, SearchState>(
        builder: (context, state) {
          if (state is SearchInitial) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.search, size: 80, color: AppColors.grey.withValues(alpha: 0.3)), const SizedBox(height: 16), Text('Search for your favorite books', style: AppTextStyles.bodyLarge.copyWith(color: AppColors.grey))]));
          if (state is SearchLoading) return Shimmer.fromColors(baseColor: Colors.grey[300]!, highlightColor: Colors.grey[100]!, child: GridView.builder(padding: const EdgeInsets.all(16), gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: crossAxisCount, childAspectRatio: 0.65, crossAxisSpacing: 12, mainAxisSpacing: 12), itemCount: 6, itemBuilder: (context, index) => Container(decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(12)))));
          if (state is SearchEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.search_off, size: 80, color: AppColors.grey.withValues(alpha: 0.3)), const SizedBox(height: 16), Text(AppStrings.noResults, style: AppTextStyles.headingSmall), const SizedBox(height: 8), Text('Try different keywords', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.grey))]));
          if (state is SearchError) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.error_outline, size: 64, color: AppColors.error), const SizedBox(height: 16), Text(state.message, style: AppTextStyles.bodyMedium)]));
          if (state is SearchLoaded) return GridView.builder(padding: const EdgeInsets.all(16), gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: crossAxisCount, childAspectRatio: 0.65, crossAxisSpacing: 12, mainAxisSpacing: 12), itemCount: state.books.length, itemBuilder: (context, index) { final book = state.books[index]; return BookCard(book: book, onTap: () => context.go('/home/book-detail', extra: book)).animate().fadeIn(duration: 300.ms, delay: Duration(milliseconds: index * 50)); });
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
