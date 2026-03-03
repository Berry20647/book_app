import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../home/domain/entity/book_entity.dart';
import '../../../data/data_source/remote_datasource/profile_remote_datasource.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileViewModel extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRemoteDataSource remoteDataSource;

  ProfileViewModel({required this.remoteDataSource}) : super(ProfileInitial()) {
    on<ProfileLoadRequested>(_onLoad);
    on<ProfileWishlistToggled>(_onWishlistToggled);
    on<ProfileOrderAdded>(_onOrderAdded);
  }

  Future<void> _onLoad(ProfileLoadRequested event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());
    try {
      final wishlist = await remoteDataSource.getWishlist();
      final orders = await remoteDataSource.getOrders();
      emit(ProfileLoaded(wishlist: wishlist, orders: orders));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> _onWishlistToggled(ProfileWishlistToggled event, Emitter<ProfileState> emit) async {
    try {
      await remoteDataSource.toggleWishlist(event.book.id);
      final wishlist = await remoteDataSource.getWishlist();
      final orders = await remoteDataSource.getOrders();
      emit(ProfileLoaded(wishlist: wishlist, orders: orders));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> _onOrderAdded(ProfileOrderAdded event, Emitter<ProfileState> emit) async {
    try {
      await remoteDataSource.placeOrder(event.order);
      final wishlist = await remoteDataSource.getWishlist();
      final orders = await remoteDataSource.getOrders();
      emit(ProfileLoaded(wishlist: wishlist, orders: orders));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }
}
