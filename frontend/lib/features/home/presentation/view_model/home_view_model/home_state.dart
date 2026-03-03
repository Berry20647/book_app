part of 'home_view_model.dart';

abstract class HomeState extends Equatable {
  const HomeState();
  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}
class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<BookEntity> recommended;
  final List<BookEntity> categoryBooks;
  final String selectedCategory;
  final bool isLoadingCategory;

  const HomeLoaded({required this.recommended, required this.categoryBooks, required this.selectedCategory, this.isLoadingCategory = false});

  @override
  List<Object?> get props => [recommended, categoryBooks, selectedCategory, isLoadingCategory];
}

class HomeError extends HomeState {
  final String message;
  const HomeError(this.message);
  @override
  List<Object?> get props => [message];
}
