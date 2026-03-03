import 'package:dartz/dartz.dart';
import '../../../../app/use_case/use_case.dart';
import '../../../../core/common/error/failure.dart';
import '../repository/auth_repository.dart';

class LogoutUseCase extends UseCase<void, NoParams> {
  final AuthRepository repository;
  LogoutUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) {
    return repository.logout();
  }
}
