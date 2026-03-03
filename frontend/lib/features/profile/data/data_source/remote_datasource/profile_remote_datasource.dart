import 'package:dio/dio.dart';
import '../../../../../app/constant/api_endpoints.dart';
import '../../../../../core/common/error/exceptions.dart';
import '../../../../home/data/dto/model/book_api_model.dart';
import '../../../../home/domain/entity/book_entity.dart';

abstract class ProfileRemoteDataSource {
  Future<List<BookEntity>> getWishlist();
  Future<void> toggleWishlist(String bookId);
  Future<List<Map<String, dynamic>>> getOrders();
  Future<void> placeOrder(Map<String, dynamic> orderData);
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final Dio dio;
  ProfileRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<BookEntity>> getWishlist() async {
    try {
      final response = await dio.get(ApiEndpoints.wishlist);
      final books = response.data['books'] as List? ?? [];
      return books.map((j) => BookApiModel.fromJson(j as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ServerException(e.response?.data?['message'] ?? 'Failed to get wishlist');
    }
  }

  @override
  Future<void> toggleWishlist(String bookId) async {
    try {
      await dio.post(ApiEndpoints.wishlist, data: {'bookId': bookId});
    } on DioException catch (e) {
      throw ServerException(e.response?.data?['message'] ?? 'Failed to update wishlist');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getOrders() async {
    try {
      final response = await dio.get(ApiEndpoints.orders);
      return (response.data as List).map((o) => o as Map<String, dynamic>).toList();
    } on DioException catch (e) {
      throw ServerException(e.response?.data?['message'] ?? 'Failed to get orders');
    }
  }

  @override
  Future<void> placeOrder(Map<String, dynamic> orderData) async {
    try {
      await dio.post(ApiEndpoints.orders, data: orderData);
    } on DioException catch (e) {
      throw ServerException(e.response?.data?['message'] ?? 'Failed to place order');
    }
  }
}
