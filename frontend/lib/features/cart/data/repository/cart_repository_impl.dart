import 'package:dartz/dartz.dart';
import '../../../../core/common/error/exceptions.dart';
import '../../../../core/common/error/failure.dart';
import '../../../home/domain/entity/book_entity.dart';
import '../../domain/entity/cart_item_entity.dart';
import '../../domain/repository/cart_repository.dart';
import '../data_source/remote_datasource/cart_remote_datasource.dart';

class CartRepositoryImpl implements CartRepository {
  final CartRemoteDataSource remoteDataSource;
  CartRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<CartItemEntity>>> getCartItems() async {
    try { return Right(await remoteDataSource.getCartItems()); }
    on ServerException catch (e) { return Left(ServerFailure(e.message)); }
  }

  @override
  Future<Either<Failure, void>> addToCart(BookEntity book) async {
    try { await remoteDataSource.addToCart(book.id); return const Right(null); }
    on ServerException catch (e) { return Left(ServerFailure(e.message)); }
  }

  @override
  Future<Either<Failure, void>> removeFromCart(String bookId) async {
    try { await remoteDataSource.removeFromCart(bookId); return const Right(null); }
    on ServerException catch (e) { return Left(ServerFailure(e.message)); }
  }

  @override
  Future<Either<Failure, void>> updateQuantity(String bookId, int quantity) async {
    try { await remoteDataSource.updateQuantity(bookId, quantity); return const Right(null); }
    on ServerException catch (e) { return Left(ServerFailure(e.message)); }
  }

  @override
  Future<Either<Failure, void>> clearCart() async {
    try { await remoteDataSource.clearCart(); return const Right(null); }
    on ServerException catch (e) { return Left(ServerFailure(e.message)); }
  }
}
