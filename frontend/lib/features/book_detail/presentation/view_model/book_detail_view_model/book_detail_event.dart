part of 'book_detail_view_model.dart';

abstract class BookDetailEvent extends Equatable {
  const BookDetailEvent();
  @override
  List<Object?> get props => [];
}

class BookDetailLoadRequested extends BookDetailEvent {
  final String bookId;
  const BookDetailLoadRequested(this.bookId);
  @override
  List<Object?> get props => [bookId];
}

class BookDetailLoadWithEntity extends BookDetailEvent {
  final BookEntity book;
  const BookDetailLoadWithEntity(this.book);
  @override
  List<Object?> get props => [book];
}
