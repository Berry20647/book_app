import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../app/use_case/use_case.dart';
import '../../../domain/entity/book_entity.dart';
import '../../../domain/use_case/get_recommended_books_usecase.dart';
import '../../../domain/use_case/get_books_by_category_usecase.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeViewModel extends Bloc<HomeEvent, HomeState> {
  final GetRecommendedBooksUseCase getRecommendedBooks;
  final GetBooksByCategoryUseCase getBooksByCategory;

  HomeViewModel({required this.getRecommendedBooks, required this.getBooksByCategory}) : super(HomeInitial()) {
    on<HomeLoadRequested>(_onLoadRequested);
    on<HomeCategoryChanged>(_onCategoryChanged);
  }

  Future<void> _onLoadRequested(HomeLoadRequested event, Emitter<HomeState> emit) async {
    emit(HomeLoading());
    final recommendedResult = await getRecommendedBooks(NoParams());
    final categoryResult = await getBooksByCategory(const CategoryParams(category: 'Fiction'));
    recommendedResult.fold(
      (failure) => emit(HomeError(failure.message)),
      (recommended) {
        categoryResult.fold(
          (failure) => emit(HomeLoaded(recommended: recommended, categoryBooks: [], selectedCategory: 'Fiction')),
          (categoryBooks) => emit(HomeLoaded(recommended: recommended, categoryBooks: categoryBooks, selectedCategory: 'Fiction')),
        );
      },
    );
  }

  Future<void> _onCategoryChanged(HomeCategoryChanged event, Emitter<HomeState> emit) async {
    final currentState = state;
    if (currentState is HomeLoaded) {
      emit(HomeLoaded(recommended: currentState.recommended, categoryBooks: currentState.categoryBooks, selectedCategory: event.category, isLoadingCategory: true));
      final result = await getBooksByCategory(CategoryParams(category: event.category));
      result.fold(
        (failure) => emit(HomeLoaded(recommended: currentState.recommended, categoryBooks: [], selectedCategory: event.category)),
        (books) => emit(HomeLoaded(recommended: currentState.recommended, categoryBooks: books, selectedCategory: event.category)),
      );
    }
  }
}
