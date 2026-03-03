part of 'cart_view_model.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();
  @override
  List<Object?> get props => [];
}

class CartLoadRequested extends CartEvent {}

class CartItemAdded extends CartEvent {
  final BookEntity book;
  const CartItemAdded(this.book);
  @override
  List<Object?> get props => [book];
}

class CartItemRemoved extends CartEvent {
  final String bookId;
  const CartItemRemoved(this.bookId);
  @override
  List<Object?> get props => [bookId];
}

class CartItemQuantityUpdated extends CartEvent {
  final String bookId;
  final int quantity;
  const CartItemQuantityUpdated({required this.bookId, required this.quantity});
  @override
  List<Object?> get props => [bookId, quantity];
}

class CartCleared extends CartEvent {}
