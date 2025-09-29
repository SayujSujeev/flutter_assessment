import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_assessment/features/users/domain/entities/app_user.dart';
import 'package:flutter_assessment/features/users/domain/usecases/get_users_usecase.dart';

part 'users_event.dart';
part 'users_state.dart';

class UsersBloc extends Bloc<UsersEvent, UsersState> {
  final GetUsersUseCase getUsersUseCase;

  UsersBloc(this.getUsersUseCase) : super(const UsersState.initial()) {
    on<UsersRequested>((event, emit) async {
      emit(state.copyWith(status: UsersStatus.loading));
      final result = await getUsersUseCase();
      result.fold(
        (failure) => emit(state.copyWith(status: UsersStatus.failure, errorMessage: failure.message)),
        (users) => emit(state.copyWith(status: UsersStatus.success, users: users)),
      );
    });
  }
}


