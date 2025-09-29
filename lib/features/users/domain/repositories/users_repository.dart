import 'package:dartz/dartz.dart';
import 'package:flutter_assessment/core/errors/failures.dart';
import 'package:flutter_assessment/features/users/domain/entities/app_user.dart';

abstract class UsersRepository {
  Future<Either<Failure, List<AppUser>>> getUsers();
}


