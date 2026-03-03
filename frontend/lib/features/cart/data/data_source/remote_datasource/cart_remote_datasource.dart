import 'package:dio/dio.dart';
import '../../../../../app/constant/api_endpoints.dart';
import '../../../../../core/common/error/exceptions.dart';
import '../../../../home/data/dto/model/book_api_model.dart';
import '../../../domain/entity/cart_item_entity.dart';

abstract class CartRemoteDataSource {
  Future<List<CartItemEntity>> getCartItems();
  Future<void> addToCart(String bookId);
  Future<void> removeFromCart(String bookId);
  Future<void> updateQuantity(String bookId, int quantity);
  Future<void> clearCart();
}

class CartRemoteDataSourceImpl implements CartRemoteDataSource {
  final Dio dio;
  CartRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<CartItemEntity>> getCartItems() async {
    try {
      final response = await dio.get(ApiEndpoints.cart);
      final items = response.data['items'] as List? ?? [];
      return items.map((item) {
        final bookData = item['book'] as Map<String, dynamic>? ?? {};
        final book = BookApiModel.fromJson(bookData);
        return CartItemEntity(book: book, quantity: item['quantity'] ?? 1);
      }).toList();
    } on DioException catch (e) {
      throw ServerException(e.response?.data?['message'] ?? 'Failed to get cart');
    }
  }

  @override
  Future<void> addToCart(String bookId) async {
    try {
      await dio.post(ApiEndpoints.cart, data: {'bookId': bookId});
    } on DioException catch (e) {
      throw ServerException(e.response?.data?['message'] ?? 'Failed to add to cart');
    }
  }

  @override
  Future<void> removeFromCart(String bookId) async {
    try {
      await dio.delete('${ApiEndpoints.cart}/$bookId');
    } on DioException catch (e) {
      throw ServerException(e.response?.data?['message'] ?? 'Failed to remove from cart');
    }
  }

  @override
  Future<void> updateQuantity(String bookId, int quantity) async {
    try {
      await dio.put('${ApiEndpoints.cart}/$bookId', data: {'quantity': quantity});
    } on DioException catch (e) {
      throw ServerException(e.response?.data?['message'] ?? 'Failed to update quantity');
    }
  }

  @override
  Future<void> clearCart() async {
    try {
      await dio.delete(ApiEndpoints.cart);
    } on DioException catch (e) {
      throw ServerException(e.response?.data?['message'] ?? 'Failed to clear cart');
    }
  }
}
