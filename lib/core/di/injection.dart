import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_assessment/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:flutter_assessment/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_assessment/features/auth/domain/usecases/login_usecase.dart';
import 'package:flutter_assessment/features/users/data/repositories/users_repository_impl.dart';
import 'package:flutter_assessment/features/users/domain/repositories/users_repository.dart';
import 'package:flutter_assessment/features/users/domain/usecases/get_users_usecase.dart';
import 'package:flutter_assessment/features/video_call/data/repositories/chime_repository_impl.dart';
import 'package:flutter_assessment/features/video_call/domain/repositories/video_call_repository.dart';
import 'package:flutter_assessment/features/video_call/domain/usecases/join_call_usecase.dart';

final GetIt serviceLocator = GetIt.instance;

Future<void> configureDependencies() async {
  // Core
  serviceLocator.registerLazySingleton<Dio>(() => Dio());
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  serviceLocator.registerSingleton<SharedPreferences>(prefs);
  serviceLocator.registerLazySingleton<FlutterLocalNotificationsPlugin>(() => FlutterLocalNotificationsPlugin());

  // Auth
  serviceLocator.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(serviceLocator()));
  serviceLocator.registerFactory<LoginUseCase>(() => LoginUseCase(serviceLocator()));

  // Users
  serviceLocator.registerLazySingleton<UsersRepository>(
    () => UsersRepositoryImpl(dio: serviceLocator(), prefs: serviceLocator()),
  );
  serviceLocator.registerFactory<GetUsersUseCase>(() => GetUsersUseCase(serviceLocator()));

  // Video Call
  serviceLocator.registerFactory<VideoCallRepository>(() => ChimeRepositoryImpl());
  serviceLocator.registerFactory<JoinCallUseCase>(() => JoinCallUseCase(serviceLocator()));
}


