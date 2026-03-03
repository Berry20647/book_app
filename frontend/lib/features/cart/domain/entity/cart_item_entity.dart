import 'package:equatable/equatable.dart';
import '../../../home/domain/entity/book_entity.dart';

class CartItemEntity extends Equatable {
  final BookEntity book;
  final int quantity;
  const CartItemEntity({required this.book, required this.quantity});
  double get totalPrice => book.price * quantity;
  CartItemEntity copyWith({int? quantity}) => CartItemEntity(book: book, quantity: quantity ?? this.quantity);
  @override
  List<Object?> get props => [book, quantity];
}
