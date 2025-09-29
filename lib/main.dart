import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_assessment/core/di/injection.dart';
import 'package:flutter_assessment/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_assessment/features/auth/presentation/pages/login_page.dart';
import 'package:flutter_assessment/features/users/presentation/bloc/users_bloc.dart';
import 'package:flutter_assessment/features/users/presentation/pages/users_page.dart';
import 'package:flutter_assessment/core/notifications/call_notification_service.dart';
import 'package:flutter_assessment/features/video_call/presentation/bloc/video_call_bloc.dart';
import 'package:flutter_assessment/features/video_call/presentation/pages/chime_video_call_page.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  // Initialize notifications
  final FlutterLocalNotificationsPlugin plugin = serviceLocator();
  final CallNotificationService notificationService = CallNotificationService(plugin, _rootNavigatorKey);
  await notificationService.initialize();
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Assessment',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      navigatorKey: _rootNavigatorKey,
      onGenerateRoute: (settings) {
        if (settings.name == '/videoCall') {
          final String meetingId = settings.arguments as String? ?? 'mock-meeting';
          return MaterialPageRoute(
            builder: (_) => BlocProvider<VideoCallBloc>(
              create: (_) => VideoCallBloc(
                joinCallUseCase: serviceLocator(),
                repository: serviceLocator(),
              )..add(const VideoCallInitializeRequested()),
              child: ChimeVideoCallPage(meetingId: meetingId),
            ),
          );
        }
        return null;
      },
      home: BlocProvider<AuthBloc>(
        create: (_) => AuthBloc(serviceLocator()) ,
        child: Builder(
          builder: (context) {
            return Scaffold(
              body: LoginPageListener(
                child: const LoginPage(),
              ),
            );
          },
        ),
      ),
    );
  }
}

class LoginPageListener extends StatelessWidget {
  final Widget child;
  const LoginPageListener({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, dynamic>(
      listenWhen: (prev, curr) => curr is AuthState && curr.status == AuthStatus.authenticated,
      listener: (context, state) {
        if (state is AuthState && state.status == AuthStatus.authenticated) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => BlocProvider<UsersBloc>(
                create: (_) => UsersBloc(serviceLocator())..add(const UsersRequested()),
                child: const UsersPage(),
              ),
            ),
          );
        }
      },
      child: child,
    );
  }
}

