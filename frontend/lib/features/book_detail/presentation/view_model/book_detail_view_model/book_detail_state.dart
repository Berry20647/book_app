part of 'book_detail_view_model.dart';

abstract class BookDetailState extends Equatable {
  const BookDetailState();
  @override
  List<Object?> get props => [];
}

class BookDetailInitial extends BookDetailState {}
class BookDetailLoading extends BookDetailState {}

class BookDetailLoaded extends BookDetailState {
  final BookEntity book;
  final List<BookEntity> similarBooks;
  const BookDetailLoaded({required this.book, required this.similarBooks});
  @override
  List<Object?> get props => [book, similarBooks];
}

class BookDetailError extends BookDetailState {
  final String message;
  const BookDetailError(this.message);
  @override
  List<Object?> get props => [message];
}
