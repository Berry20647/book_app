import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../app/use_case/use_case.dart';
import '../../../../core/common/error/failure.dart';
import '../../../home/domain/entity/book_entity.dart';
import '../../../home/domain/repository/book_repository.dart';

class GetBookDetailUseCase extends UseCase<BookEntity, BookDetailParams> {
  final BookRepository repository;
  GetBookDetailUseCase(this.repository);

  @override
  Future<Either<Failure, BookEntity>> call(BookDetailParams params) {
    return repository.getBookDetail(params.bookId);
  }
}

class BookDetailParams extends Equatable {
  final String bookId;
  const BookDetailParams({required this.bookId});
  @override
  List<Object?> get props => [bookId];
}
