import 'package:dartz/dartz.dart';
import '../../../../core/common/error/failure.dart';
import '../entity/auth_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, AuthEntity>> login(String email, String password);
  Future<Either<Failure, AuthEntity>> register(String name, String email, String password);
  Future<Either<Failure, void>> logout();
  Future<Either<Failure, AuthEntity?>> getStoredSession();
  Future<Either<Failure, void>> updateProfile(String name);
}
