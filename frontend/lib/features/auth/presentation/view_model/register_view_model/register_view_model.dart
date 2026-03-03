import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entity/auth_entity.dart';
import '../../../domain/use_case/register_usecase.dart';

part 'register_event.dart';
part 'register_state.dart';

class RegisterViewModel extends Bloc<RegisterEvent, RegisterState> {
  final RegisterUseCase registerUseCase;

  RegisterViewModel({required this.registerUseCase}) : super(RegisterInitial()) {
    on<RegisterRequested>(_onRegister);
  }

  Future<void> _onRegister(RegisterRequested event, Emitter<RegisterState> emit) async {
    emit(RegisterLoading());
    final result = await registerUseCase(
      RegisterParams(name: event.name, email: event.email, password: event.password),
    );
    result.fold(
      (failure) => emit(RegisterFailureState(failure.message)),
      (auth) => emit(RegisterSuccess(auth)),
    );
  }
}
