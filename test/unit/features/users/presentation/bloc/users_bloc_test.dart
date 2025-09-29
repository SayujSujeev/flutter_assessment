import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_assessment/core/errors/failures.dart';
import 'package:flutter_assessment/features/users/domain/entities/app_user.dart';
import 'package:flutter_assessment/features/users/domain/repositories/users_repository.dart';
import 'package:flutter_assessment/features/users/domain/usecases/get_users_usecase.dart';
import 'package:flutter_assessment/features/users/presentation/bloc/users_bloc.dart';

class _FakeUsersRepo implements UsersRepository {
  final bool fail;
  _FakeUsersRepo({this.fail = false});

  @override
  Future<Either<Failure, List<AppUser>>> getUsers() async {
    if (fail) return const Left(NetworkFailure('Failed'));
    return Right(<AppUser>[
      const AppUser(id: 1, name: 'John Doe', avatarUrl: 'https://example.com/a.png'),
      const AppUser(id: 2, name: 'Jane Doe', avatarUrl: 'https://example.com/b.png'),
    ]);
  }
}

void main() {
  group('UsersBloc', () {
    blocTest<UsersBloc, UsersState>(
      'emits [loading, success] with users',
      build: () => UsersBloc(GetUsersUseCase(_FakeUsersRepo())),
      act: (bloc) => bloc.add(const UsersRequested()),
      expect: () => <UsersState>[
        const UsersState(status: UsersStatus.loading),
        UsersState(status: UsersStatus.success, users: const <AppUser>[
          AppUser(id: 1, name: 'John Doe', avatarUrl: 'https://example.com/a.png'),
          AppUser(id: 2, name: 'Jane Doe', avatarUrl: 'https://example.com/b.png'),
        ]),
      ],
    );

    blocTest<UsersBloc, UsersState>(
      'emits [loading, failure] when repo fails',
      build: () => UsersBloc(GetUsersUseCase(_FakeUsersRepo(fail: true))),
      act: (bloc) => bloc.add(const UsersRequested()),
      expect: () => <UsersState>[
        const UsersState(status: UsersStatus.loading),
        const UsersState(status: UsersStatus.failure, errorMessage: 'Failed'),
      ],
    );
  });
}


