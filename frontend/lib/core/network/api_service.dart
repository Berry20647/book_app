import 'package:dio/dio.dart';
import '../../app/constant/api_endpoints.dart';
import '../../app/shared_pref/token_shared_pref.dart';
import 'dio_error_interceptor.dart';

class ApiService {
  late final Dio dio;
  final TokenSharedPref tokenSharedPref;

  ApiService({required this.tokenSharedPref}) {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    dio.interceptors.add(DioErrorInterceptor(tokenSharedPref));
    dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
  }
}
