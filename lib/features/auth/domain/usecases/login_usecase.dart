import 'package:dartz/dartz.dart';
import 'package:flutter_assessment/core/errors/failures.dart';
import 'package:flutter_assessment/features/auth/domain/entities/user.dart';
import 'package:flutter_assessment/features/auth/domain/repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  Future<Either<Failure, User>> call({required String email, required String password}) {
    return repository.login(email: email, password: password);
  }
}


