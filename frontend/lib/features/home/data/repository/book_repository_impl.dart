import 'package:dartz/dartz.dart';
import '../../../../core/common/error/exceptions.dart';
import '../../../../core/common/error/failure.dart';
import '../../domain/entity/book_entity.dart';
import '../../domain/repository/book_repository.dart';
import '../data_source/remote_datasource/book_remote_datasource.dart';

class BookRepositoryImpl implements BookRepository {
  final BookRemoteDataSource remoteDataSource;
  BookRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<BookEntity>>> getRecommendedBooks() async {
    try {
      final books = await remoteDataSource.getRecommendedBooks();
      return Right(books);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<BookEntity>>> getBooksByCategory(String category) async {
    try {
      final books = await remoteDataSource.getBooksByCategory(category);
      return Right(books);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<BookEntity>>> searchBooks(String query, {int limit = 20}) async {
    try {
      final books = await remoteDataSource.searchBooks(query, limit: limit);
      return Right(books);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, BookEntity>> getBookDetail(String bookId) async {
    try {
      final book = await remoteDataSource.getBookDetail(bookId);
      return Right(book);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
