part of 'profile_view_model.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();
  @override
  List<Object?> get props => [];
}

class ProfileLoadRequested extends ProfileEvent {}

class ProfileWishlistToggled extends ProfileEvent {
  final BookEntity book;
  const ProfileWishlistToggled(this.book);
  @override
  List<Object?> get props => [book];
}

class ProfileOrderAdded extends ProfileEvent {
  final Map<String, dynamic> order;
  const ProfileOrderAdded(this.order);
  @override
  List<Object?> get props => [order];
}
