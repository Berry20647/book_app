import 'package:dio/dio.dart';
import '../../app/shared_pref/token_shared_pref.dart';

class DioErrorInterceptor extends Interceptor {
  final TokenSharedPref tokenSharedPref;

  DioErrorInterceptor(this.tokenSharedPref);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = tokenSharedPref.getToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.next(err);
  }
}
