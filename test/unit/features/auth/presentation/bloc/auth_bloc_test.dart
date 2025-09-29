import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_assessment/features/auth/domain/entities/user.dart';
import 'package:flutter_assessment/features/auth/domain/usecases/login_usecase.dart';
import 'package:flutter_assessment/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_assessment/core/errors/failures.dart';
import 'package:flutter_assessment/features/auth/domain/repositories/auth_repository.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<Either<Failure, User>> login({required String email, required String password}) async {
    if (email == 'test@test.com' && password == 'password@123') {
      return Right(const User(id: '1', email: 'test@test.com'));
    }
    return const Left(NetworkFailure('Invalid credentials'));
  }
}

void main() {
  group('AuthBloc', () {
    late LoginUseCase loginUseCase;

    setUp(() {
      loginUseCase = LoginUseCase(_FakeAuthRepository());
    });

    blocTest<AuthBloc, AuthState>(
      'emits [loading, authenticated] on successful login',
      build: () => AuthBloc(loginUseCase),
      act: (bloc) => bloc.add(const LoginSubmitted(email: 'test@test.com', password: 'password@123')),
      expect: () => <AuthState>[
        const AuthState(status: AuthStatus.loading),
        const AuthState(status: AuthStatus.authenticated, user: User(id: '1', email: 'test@test.com')),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [loading, failure] on failed login',
      build: () => AuthBloc(loginUseCase),
      act: (bloc) => bloc.add(const LoginSubmitted(email: 'wrong@example.com', password: 'bad')),
      expect: () => <AuthState>[
        const AuthState(status: AuthStatus.loading),
        const AuthState(status: AuthStatus.failure, errorMessage: 'Invalid credentials'),
      ],
    );
  });
}


