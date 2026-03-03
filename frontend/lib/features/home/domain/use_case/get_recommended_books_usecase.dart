import 'package:dartz/dartz.dart';
import '../../../../app/use_case/use_case.dart';
import '../../../../core/common/error/failure.dart';
import '../entity/book_entity.dart';
import '../repository/book_repository.dart';

class GetRecommendedBooksUseCase extends UseCase<List<BookEntity>, NoParams> {
  final BookRepository repository;
  GetRecommendedBooksUseCase(this.repository);

  @override
  Future<Either<Failure, List<BookEntity>>> call(NoParams params) {
    return repository.getRecommendedBooks();
  }
}
