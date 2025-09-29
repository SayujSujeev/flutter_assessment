import 'package:dartz/dartz.dart';
import 'package:flutter_assessment/core/errors/failures.dart';
import 'package:flutter_assessment/features/users/domain/entities/app_user.dart';
import 'package:flutter_assessment/features/users/domain/repositories/users_repository.dart';

class GetUsersUseCase {
  final UsersRepository repository;
  GetUsersUseCase(this.repository);

  Future<Either<Failure, List<AppUser>>> call() => repository.getUsers();
}


