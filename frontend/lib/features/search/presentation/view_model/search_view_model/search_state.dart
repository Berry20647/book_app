part of 'search_view_model.dart';

abstract class SearchState extends Equatable {
  const SearchState();
  @override
  List<Object?> get props => [];
}

class SearchInitial extends SearchState {
  const SearchInitial();
}

class SearchLoading extends SearchState {}

class SearchLoaded extends SearchState {
  final List<BookEntity> books;
  final String query;
  const SearchLoaded({required this.books, required this.query});
  @override
  List<Object?> get props => [books, query];
}

class SearchEmpty extends SearchState {}

class SearchError extends SearchState {
  final String message;
  const SearchError(this.message);
  @override
  List<Object?> get props => [message];
}
