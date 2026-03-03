import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../app/use_case/use_case.dart';
import '../../../../core/common/error/failure.dart';
import '../../../home/domain/entity/book_entity.dart';
import '../../../home/domain/repository/book_repository.dart';

class SearchBooksUseCase extends UseCase<List<BookEntity>, SearchParams> {
  final BookRepository repository;
  SearchBooksUseCase(this.repository);

  @override
  Future<Either<Failure, List<BookEntity>>> call(SearchParams params) {
    return repository.searchBooks(params.query, limit: params.limit);
  }
}

class SearchParams extends Equatable {
  final String query;
  final int limit;
  const SearchParams({required this.query, this.limit = 20});
  @override
  List<Object?> get props => [query, limit];
}
