import 'package:dartz/dartz.dart';
import '../../../../core/common/error/failure.dart';
import '../entity/book_entity.dart';

abstract class BookRepository {
  Future<Either<Failure, List<BookEntity>>> getRecommendedBooks();
  Future<Either<Failure, List<BookEntity>>> getBooksByCategory(String category);
  Future<Either<Failure, List<BookEntity>>> searchBooks(String query, {int limit = 20});
  Future<Either<Failure, BookEntity>> getBookDetail(String bookId);
}
