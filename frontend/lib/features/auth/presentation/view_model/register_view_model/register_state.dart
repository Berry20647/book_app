part of 'register_view_model.dart';

abstract class RegisterState extends Equatable {
  const RegisterState();
  @override
  List<Object?> get props => [];
}

class RegisterInitial extends RegisterState {}
class RegisterLoading extends RegisterState {}

class RegisterSuccess extends RegisterState {
  final AuthEntity user;
  const RegisterSuccess(this.user);
  @override
  List<Object?> get props => [user];
}

class RegisterFailureState extends RegisterState {
  final String message;
  const RegisterFailureState(this.message);
  @override
  List<Object?> get props => [message];
}
