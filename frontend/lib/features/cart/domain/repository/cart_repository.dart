import 'package:dartz/dartz.dart';
import '../../../../core/common/error/failure.dart';
import '../../../home/domain/entity/book_entity.dart';
import '../entity/cart_item_entity.dart';

abstract class CartRepository {
  Future<Either<Failure, List<CartItemEntity>>> getCartItems();
  Future<Either<Failure, void>> addToCart(BookEntity book);
  Future<Either<Failure, void>> removeFromCart(String bookId);
  Future<Either<Failure, void>> updateQuantity(String bookId, int quantity);
  Future<Either<Failure, void>> clearCart();
}
