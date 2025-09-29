import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_assessment/features/auth/domain/entities/user.dart';
import 'package:flutter_assessment/features/auth/domain/usecases/login_usecase.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;

  AuthBloc(this.loginUseCase) : super(const AuthState.initial()) {
    on<LoginSubmitted>((event, emit) async {
      emit(state.copyWith(status: AuthStatus.loading, errorMessage: null));
      final result = await loginUseCase(email: event.email, password: event.password);
      result.fold(
        (failure) => emit(state.copyWith(status: AuthStatus.failure, errorMessage: failure.message)),
        (user) => emit(state.copyWith(status: AuthStatus.authenticated, user: user)),
      );
    });
  }
}


