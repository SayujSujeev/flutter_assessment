import 'package:flutter/material.dart';
import 'package:flutter_assessment/features/users/domain/entities/app_user.dart';
import 'package:flutter_assessment/features/users/domain/repositories/users_repository.dart';
import 'package:flutter_assessment/features/users/domain/usecases/get_users_usecase.dart';
import 'package:flutter_assessment/features/users/presentation/bloc/users_bloc.dart';
import 'package:flutter_assessment/features/users/presentation/pages/users_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_assessment/core/errors/failures.dart';

class _FakeUsersRepo implements UsersRepository {
  @override
  Future<Either<Failure, List<AppUser>>> getUsers() async {
    return Right(<AppUser>[
      const AppUser(id: 1, name: 'John Doe', avatarUrl: 'https://example.com/a.png'),
      const AppUser(id: 2, name: 'Jane Doe', avatarUrl: 'https://example.com/b.png'),
    ]);
  }
}

void main() {
  testWidgets('renders list of users', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<UsersBloc>(
          create: (_) => UsersBloc(GetUsersUseCase(_FakeUsersRepo()))..add(const UsersRequested()),
          child: const UsersPage(),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('John Doe'), findsOneWidget);
    expect(find.text('Jane Doe'), findsOneWidget);
  });
}


