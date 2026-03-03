part of 'cart_view_model.dart';

abstract class CartState extends Equatable {
  const CartState();
  int get itemCount => 0;
  @override
  List<Object?> get props => [];
}

class CartInitial extends CartState {}
class CartLoading extends CartState {}

class CartLoaded extends CartState {
  final List<CartItemEntity> items;
  const CartLoaded({required this.items});
  @override
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal => items.fold(0, (sum, item) => sum + item.totalPrice);
  double get delivery => items.isEmpty ? 0 : 100;
  double get total => subtotal + delivery;
  @override
  List<Object?> get props => [items];
}

class CartError extends CartState {
  final String message;
  const CartError(this.message);
  @override
  List<Object?> get props => [message];
}
