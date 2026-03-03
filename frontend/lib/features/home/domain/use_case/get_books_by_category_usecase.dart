import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../app/use_case/use_case.dart';
import '../../../../core/common/error/failure.dart';
import '../entity/book_entity.dart';
import '../repository/book_repository.dart';

class GetBooksByCategoryUseCase extends UseCase<List<BookEntity>, CategoryParams> {
  final BookRepository repository;
  GetBooksByCategoryUseCase(this.repository);

  @override
  Future<Either<Failure, List<BookEntity>>> call(CategoryParams params) {
    return repository.getBooksByCategory(params.category);
  }
}

class CategoryParams extends Equatable {
  final String category;
  const CategoryParams({required this.category});
  @override
  List<Object?> get props => [category];
}
