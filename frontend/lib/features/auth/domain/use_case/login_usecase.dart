import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../app/use_case/use_case.dart';
import '../../../../core/common/error/failure.dart';
import '../entity/auth_entity.dart';
import '../repository/auth_repository.dart';

class LoginUseCase extends UseCase<AuthEntity, LoginParams> {
  final AuthRepository repository;
  LoginUseCase(this.repository);

  @override
  Future<Either<Failure, AuthEntity>> call(LoginParams params) {
    return repository.login(params.email, params.password);
  }
}

class LoginParams extends Equatable {
  final String email;
  final String password;
  const LoginParams({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}
