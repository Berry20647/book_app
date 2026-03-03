import 'dart:convert';
import 'package:dartz/dartz.dart';
import '../../../../app/shared_pref/token_shared_pref.dart';
import '../../../../core/common/error/exceptions.dart';
import '../../../../core/common/error/failure.dart';
import '../../domain/entity/auth_entity.dart';
import '../../domain/repository/auth_repository.dart';
import '../data_source/remote_datasource/auth_remote_datasource.dart';
import '../dto/model/auth_api_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final TokenSharedPref tokenSharedPref;

  AuthRepositoryImpl({required this.remoteDataSource, required this.tokenSharedPref});

  @override
  Future<Either<Failure, AuthEntity>> login(String email, String password) async {
    try {
      final auth = await remoteDataSource.login(email, password);
      await tokenSharedPref.saveToken(auth.token);
      await tokenSharedPref.saveUserData(jsonEncode(auth.toJson()));
      return Right(auth);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthEntity>> register(String name, String email, String password) async {
    try {
      final auth = await remoteDataSource.register(name, email, password);
      await tokenSharedPref.saveToken(auth.token);
      await tokenSharedPref.saveUserData(jsonEncode(auth.toJson()));
      return Right(auth);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await tokenSharedPref.clear();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthEntity?>> getStoredSession() async {
    try {
      final jsonStr = tokenSharedPref.getUserData();
      if (jsonStr != null && tokenSharedPref.hasToken()) {
        final auth = AuthApiModel.fromJson(jsonDecode(jsonStr));
        return Right(auth);
      }
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateProfile(String name) async {
    try {
      await remoteDataSource.updateProfile(name);
      final jsonStr = tokenSharedPref.getUserData();
      if (jsonStr != null) {
        final data = jsonDecode(jsonStr) as Map<String, dynamic>;
        data['name'] = name;
        await tokenSharedPref.saveUserData(jsonEncode(data));
      }
      return const Right(null);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
