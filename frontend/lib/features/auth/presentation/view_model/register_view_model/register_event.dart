part of 'register_view_model.dart';

abstract class RegisterEvent extends Equatable {
  const RegisterEvent();
  @override
  List<Object?> get props => [];
}

class RegisterRequested extends RegisterEvent {
  final String name;
  final String email;
  final String password;
  const RegisterRequested({required this.name, required this.email, required this.password});
  @override
  List<Object?> get props => [name, email, password];
}
