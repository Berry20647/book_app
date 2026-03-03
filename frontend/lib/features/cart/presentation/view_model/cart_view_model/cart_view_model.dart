import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../home/domain/entity/book_entity.dart';
import '../../../domain/entity/cart_item_entity.dart';
import '../../../domain/repository/cart_repository.dart';

part 'cart_event.dart';
part 'cart_state.dart';

class CartViewModel extends Bloc<CartEvent, CartState> {
  final CartRepository cartRepository;

  CartViewModel({required this.cartRepository}) : super(CartInitial()) {
    on<CartLoadRequested>(_onLoad);
    on<CartItemAdded>(_onItemAdded);
    on<CartItemRemoved>(_onItemRemoved);
    on<CartItemQuantityUpdated>(_onQuantityUpdated);
    on<CartCleared>(_onCleared);
  }

  Future<void> _onLoad(CartLoadRequested event, Emitter<CartState> emit) async {
    emit(CartLoading());
    final result = await cartRepository.getCartItems();
    result.fold((f) => emit(CartError(f.message)), (items) => emit(CartLoaded(items: items)));
  }

  Future<void> _onItemAdded(CartItemAdded event, Emitter<CartState> emit) async {
    await cartRepository.addToCart(event.book);
    final result = await cartRepository.getCartItems();
    result.fold((f) => emit(CartError(f.message)), (items) => emit(CartLoaded(items: items)));
  }

  Future<void> _onItemRemoved(CartItemRemoved event, Emitter<CartState> emit) async {
    await cartRepository.removeFromCart(event.bookId);
    final result = await cartRepository.getCartItems();
    result.fold((f) => emit(CartError(f.message)), (items) => emit(CartLoaded(items: items)));
  }

  Future<void> _onQuantityUpdated(CartItemQuantityUpdated event, Emitter<CartState> emit) async {
    await cartRepository.updateQuantity(event.bookId, event.quantity);
    final result = await cartRepository.getCartItems();
    result.fold((f) => emit(CartError(f.message)), (items) => emit(CartLoaded(items: items)));
  }

  Future<void> _onCleared(CartCleared event, Emitter<CartState> emit) async {
    await cartRepository.clearCart();
    emit(const CartLoaded(items: []));
  }
}
