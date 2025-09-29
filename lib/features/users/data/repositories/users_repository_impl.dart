import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'package:flutter_assessment/core/errors/failures.dart';
import 'package:flutter_assessment/features/users/domain/entities/app_user.dart';
import 'package:flutter_assessment/features/users/domain/repositories/users_repository.dart';

class UsersRepositoryImpl implements UsersRepository {
  static const String _cacheKey = 'users_cache_v1';
  final Dio dio;
  final SharedPreferences prefs;

  UsersRepositoryImpl({required this.dio, required this.prefs});

  @override
  Future<Either<Failure, List<AppUser>>> getUsers() async {
    // Use local JSON asset as the fake API source
    try {
      final String jsonStr = await rootBundle.loadString('assets/users.json');
      final Map<String, dynamic> map = jsonDecode(jsonStr) as Map<String, dynamic>;
      final List<AppUser> users = await _cacheAndMapReqRes(map);
      return Right(users);
    } catch (_) {}

    return _fromCacheOrFailure();
  }

  Future<List<AppUser>> _cacheAndMapReqRes(Map<String, dynamic> payload) async {
    final List<dynamic> data = payload['data'] as List<dynamic>;
    final List<AppUser> users = data
        .map((dynamic e) => AppUser(
              id: (e['id'] as num).toInt(),
              name: '${e['first_name']} ${e['last_name']}',
              avatarUrl: e['avatar'] as String,
            ))
        .toList();
    await _cacheUsers(users);
    return users;
  }

  Future<void> _cacheUsers(List<AppUser> users) async {
    final String jsonStr = jsonEncode(users
        .map((AppUser u) => <String, dynamic>{'id': u.id, 'name': u.name, 'avatar': u.avatarUrl})
        .toList());
    await prefs.setString(_cacheKey, jsonStr);
  }

  Future<Either<Failure, List<AppUser>>> _fromCacheOrFailure() async {
    final String? cached = prefs.getString(_cacheKey);
    if (cached != null) {
      final List<dynamic> list = jsonDecode(cached) as List<dynamic>;
      final List<AppUser> users = list
          .map((dynamic e) => AppUser(
                id: e['id'] as int,
                name: e['name'] as String,
                avatarUrl: e['avatar'] as String,
              ))
          .toList();
      return Right(users);
    }
    return const Left(NetworkFailure('Failed to load users'));
  }
}


