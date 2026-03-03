import 'package:dio/dio.dart';
import '../../../../../app/constant/api_endpoints.dart';
import '../../../../../core/common/error/exceptions.dart';
import '../../dto/model/auth_api_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthApiModel> login(String email, String password);
  Future<AuthApiModel> register(String name, String email, String password);
  Future<Map<String, dynamic>> getMe();
  Future<void> updateProfile(String name);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSourceImpl({required this.dio});

  @override
  Future<AuthApiModel> login(String email, String password) async {
    try {
      final response = await dio.post(
        ApiEndpoints.login,
        data: {'email': email, 'password': password},
      );
      return AuthApiModel.fromJson(response.data);
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] ?? 'Login failed';
      throw AuthException(msg);
    }
  }

  @override
  Future<AuthApiModel> register(String name, String email, String password) async {
    try {
      final response = await dio.post(
        ApiEndpoints.register,
        data: {'name': name, 'email': email, 'password': password},
      );
      return AuthApiModel.fromJson(response.data);
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] ?? 'Registration failed';
      throw AuthException(msg);
    }
  }

  @override
  Future<Map<String, dynamic>> getMe() async {
    try {
      final response = await dio.get(ApiEndpoints.me);
      return response.data;
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] ?? 'Failed to get user';
      throw AuthException(msg);
    }
  }

  @override
  Future<void> updateProfile(String name) async {
    try {
      await dio.put(ApiEndpoints.updateProfile, data: {'name': name});
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] ?? 'Failed to update profile';
      throw AuthException(msg);
    }
  }
}
