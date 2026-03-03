import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:book_haven/core/common/error/failure.dart';
import 'package:book_haven/features/auth/domain/entity/auth_entity.dart';
import 'package:book_haven/features/auth/domain/use_case/login_usecase.dart';
import 'package:book_haven/features/auth/domain/use_case/register_usecase.dart';
import 'package:book_haven/features/auth/presentation/view_model/login_view_model/login_view_model.dart';
import 'package:book_haven/features/auth/presentation/view_model/register_view_model/register_view_model.dart';

class MockLoginUseCase extends Mock implements LoginUseCase {}

class MockRegisterUseCase extends Mock implements RegisterUseCase {}

void main() {
  late MockLoginUseCase mockLoginUseCase;
  late MockRegisterUseCase mockRegisterUseCase;

  const testAuth = AuthEntity(
    id: '1',
    name: 'Test User',
    email: 'test@test.com',
    token: 'jwt_token_123',
  );

  setUpAll(() {
    registerFallbackValue(const LoginParams(email: '', password: ''));
    registerFallbackValue(
      const RegisterParams(name: '', email: '', password: ''),
    );
  });

  setUp(() {
    mockLoginUseCase = MockLoginUseCase();
    mockRegisterUseCase = MockRegisterUseCase();
  });

  group('LoginViewModel', () {
    blocTest<LoginViewModel, LoginState>(
      'initial state is LoginInitial',
      build: () => LoginViewModel(loginUseCase: mockLoginUseCase),
      verify: (vm) => expect(vm.state, isA<LoginInitial>()),
    );

    blocTest<LoginViewModel, LoginState>(
      'emits [LoginLoading, LoginSuccess] on successful login',
      build: () {
        when(() => mockLoginUseCase(any()))
            .thenAnswer((_) async => const Right(testAuth));
        return LoginViewModel(loginUseCase: mockLoginUseCase);
      },
      act: (vm) => vm.add(
        const LoginRequested(email: 'test@test.com', password: 'password'),
      ),
      expect: () => [
        isA<LoginLoading>(),
        isA<LoginSuccess>(),
      ],
      verify: (_) {
        verify(() => mockLoginUseCase(
              const LoginParams(email: 'test@test.com', password: 'password'),
            )).called(1);
      },
    );

    blocTest<LoginViewModel, LoginState>(
      'LoginSuccess contains correct user data',
      build: () {
        when(() => mockLoginUseCase(any()))
            .thenAnswer((_) async => const Right(testAuth));
        return LoginViewModel(loginUseCase: mockLoginUseCase);
      },
      act: (vm) => vm.add(
        const LoginRequested(email: 'test@test.com', password: 'password'),
      ),
      verify: (vm) {
        final state = vm.state;
        expect(state, isA<LoginSuccess>());
        expect((state as LoginSuccess).user.email, 'test@test.com');
        expect(state.user.name, 'Test User');
        expect(state.user.token, 'jwt_token_123');
      },
    );

    blocTest<LoginViewModel, LoginState>(
      'emits [LoginLoading, LoginFailure] on failed login',
      build: () {
        when(() => mockLoginUseCase(any()))
            .thenAnswer((_) async => const Left(AuthFailure('Invalid credentials')));
        return LoginViewModel(loginUseCase: mockLoginUseCase);
      },
      act: (vm) => vm.add(
        const LoginRequested(email: 'test@test.com', password: 'wrong'),
      ),
      expect: () => [
        isA<LoginLoading>(),
        isA<LoginFailure>(),
      ],
    );

    blocTest<LoginViewModel, LoginState>(
      'LoginFailure contains correct error message',
      build: () {
        when(() => mockLoginUseCase(any()))
            .thenAnswer((_) async => const Left(AuthFailure('Invalid credentials')));
        return LoginViewModel(loginUseCase: mockLoginUseCase);
      },
      act: (vm) => vm.add(
        const LoginRequested(email: 'test@test.com', password: 'wrong'),
      ),
      verify: (vm) {
        final state = vm.state;
        expect(state, isA<LoginFailure>());
        expect((state as LoginFailure).message, 'Invalid credentials');
      },
    );

    blocTest<LoginViewModel, LoginState>(
      'emits [LoginLoading, LoginFailure] on server error',
      build: () {
        when(() => mockLoginUseCase(any()))
            .thenAnswer((_) async => const Left(ServerFailure('Server error')));
        return LoginViewModel(loginUseCase: mockLoginUseCase);
      },
      act: (vm) => vm.add(
        const LoginRequested(email: 'test@test.com', password: 'password'),
      ),
      expect: () => [
        isA<LoginLoading>(),
        isA<LoginFailure>(),
      ],
    );
  });

  group('RegisterViewModel', () {
    blocTest<RegisterViewModel, RegisterState>(
      'initial state is RegisterInitial',
      build: () => RegisterViewModel(registerUseCase: mockRegisterUseCase),
      verify: (vm) => expect(vm.state, isA<RegisterInitial>()),
    );

    blocTest<RegisterViewModel, RegisterState>(
      'emits [RegisterLoading, RegisterSuccess] on successful register',
      build: () {
        when(() => mockRegisterUseCase(any()))
            .thenAnswer((_) async => const Right(testAuth));
        return RegisterViewModel(registerUseCase: mockRegisterUseCase);
      },
      act: (vm) => vm.add(
        const RegisterRequested(
          name: 'Test User',
          email: 'test@test.com',
          password: 'password',
        ),
      ),
      expect: () => [
        isA<RegisterLoading>(),
        isA<RegisterSuccess>(),
      ],
      verify: (_) {
        verify(() => mockRegisterUseCase(
              const RegisterParams(
                name: 'Test User',
                email: 'test@test.com',
                password: 'password',
              ),
            )).called(1);
      },
    );

    blocTest<RegisterViewModel, RegisterState>(
      'RegisterSuccess contains correct user data',
      build: () {
        when(() => mockRegisterUseCase(any()))
            .thenAnswer((_) async => const Right(testAuth));
        return RegisterViewModel(registerUseCase: mockRegisterUseCase);
      },
      act: (vm) => vm.add(
        const RegisterRequested(
          name: 'Test User',
          email: 'test@test.com',
          password: 'password',
        ),
      ),
      verify: (vm) {
        final state = vm.state;
        expect(state, isA<RegisterSuccess>());
        expect((state as RegisterSuccess).user.name, 'Test User');
        expect(state.user.token, isNotEmpty);
      },
    );

    blocTest<RegisterViewModel, RegisterState>(
      'emits [RegisterLoading, RegisterFailureState] on failed register',
      build: () {
        when(() => mockRegisterUseCase(any()))
            .thenAnswer((_) async => const Left(AuthFailure('Email already exists')));
        return RegisterViewModel(registerUseCase: mockRegisterUseCase);
      },
      act: (vm) => vm.add(
        const RegisterRequested(
          name: 'Test User',
          email: 'existing@test.com',
          password: 'password',
        ),
      ),
      expect: () => [
        isA<RegisterLoading>(),
        isA<RegisterFailureState>(),
      ],
    );

    blocTest<RegisterViewModel, RegisterState>(
      'RegisterFailureState contains correct error message',
      build: () {
        when(() => mockRegisterUseCase(any()))
            .thenAnswer((_) async => const Left(AuthFailure('Email already exists')));
        return RegisterViewModel(registerUseCase: mockRegisterUseCase);
      },
      act: (vm) => vm.add(
        const RegisterRequested(
          name: 'Test',
          email: 'existing@test.com',
          password: 'password',
        ),
      ),
      verify: (vm) {
        final state = vm.state;
        expect(state, isA<RegisterFailureState>());
        expect((state as RegisterFailureState).message, 'Email already exists');
      },
    );
  });
}
