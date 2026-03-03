import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../home/domain/entity/book_entity.dart';
import '../../../../home/domain/repository/book_repository.dart';

part 'book_detail_event.dart';
part 'book_detail_state.dart';

class BookDetailViewModel extends Bloc<BookDetailEvent, BookDetailState> {
  final BookRepository bookRepository;

  BookDetailViewModel({required this.bookRepository}) : super(BookDetailInitial()) {
    on<BookDetailLoadRequested>(_onLoadRequested);
    on<BookDetailLoadWithEntity>(_onLoadWithEntity);
  }

  Future<void> _onLoadRequested(BookDetailLoadRequested event, Emitter<BookDetailState> emit) async {
    emit(BookDetailLoading());
    final result = await bookRepository.getBookDetail(event.bookId);
    if (result.isLeft()) {
      result.fold(
        (failure) => emit(BookDetailError(failure.message)),
        (_) {},
      );
      return;
    }
    final book = result.getOrElse(() => throw Exception());
    final similarResult = await bookRepository.getBooksByCategory(book.category);
    final similar = similarResult.fold(
      (f) => <BookEntity>[],
      (books) => books.where((b) => b.id != book.id).take(6).toList(),
    );
    emit(BookDetailLoaded(book: book, similarBooks: similar));
  }

  Future<void> _onLoadWithEntity(BookDetailLoadWithEntity event, Emitter<BookDetailState> emit) async {
    final similarResult = await bookRepository.getBooksByCategory(event.book.category);
    final similar = similarResult.fold((f) => <BookEntity>[], (books) => books.where((b) => b.id != event.book.id).take(6).toList());
    emit(BookDetailLoaded(book: event.book, similarBooks: similar));
  }
}
