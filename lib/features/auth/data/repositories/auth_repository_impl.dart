import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_assessment/core/errors/failures.dart';
import 'package:flutter_assessment/features/auth/domain/entities/user.dart';
import 'package:flutter_assessment/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final Dio dio;

  AuthRepositoryImpl(this.dio);

  @override
  Future<Either<Failure, User>> login({required String email, required String password}) async {
    try {
      if (email == 'test@test.com' && password == 'password@123') {
        return Right(User(id: '1', email: email));
      }

      return const Left(NetworkFailure('Invalid credentials'));
    } on DioException catch (e) {
      return Left(NetworkFailure(e.message ?? 'Network error'));
    } catch (e) {
      return Left(NetworkFailure(e.toString()));
    }
  }
}


