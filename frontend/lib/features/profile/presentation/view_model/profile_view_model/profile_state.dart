part of 'profile_view_model.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();
  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {}
class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final List<BookEntity> wishlist;
  final List<Map<String, dynamic>> orders;
  const ProfileLoaded({required this.wishlist, required this.orders});
  @override
  List<Object?> get props => [wishlist, orders];
}

class ProfileError extends ProfileState {
  final String message;
  const ProfileError(this.message);
  @override
  List<Object?> get props => [message];
}
