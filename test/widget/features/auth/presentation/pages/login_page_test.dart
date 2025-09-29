import 'package:flutter/material.dart';
import 'package:flutter_assessment/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_assessment/features/auth/presentation/pages/login_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_assessment/features/auth/domain/usecases/login_usecase.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_assessment/features/auth/domain/entities/user.dart';
import 'package:flutter_assessment/core/errors/failures.dart';
import 'package:flutter_assessment/features/auth/domain/repositories/auth_repository.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<Either<Failure, User>> login({required String email, required String password}) async {
    if (email.isEmpty || password.isEmpty) {
      return const Left(NetworkFailure('Invalid'));
    }
    if (email == 'test@test.com' && password == 'password@123') {
      return Right(const User(id: '1', email: 'test@test.com'));
    }
    return const Left(NetworkFailure('Invalid'));
  }
}

void main() {
  testWidgets('shows validation messages when fields are empty', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<AuthBloc>(
          create: (_) => AuthBloc(LoginUseCase(_FakeAuthRepository())),
          child: const LoginPage(),
        ),
      ),
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pump();

    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('submits when form is valid', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<AuthBloc>(
          create: (_) => AuthBloc(LoginUseCase(_FakeAuthRepository())),
          child: const LoginPage(),
        ),
      ),
    );

    // Find fields by label to avoid index issues
    await tester.enterText(find.widgetWithText(TextFormField, 'Phone/Email'), 'test@test.com');
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'password@123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}


