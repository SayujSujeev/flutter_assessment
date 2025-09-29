import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_assessment/core/di/injection.dart';
import 'package:flutter_assessment/features/video_call/presentation/bloc/video_call_bloc.dart';
import 'package:flutter_assessment/features/video_call/presentation/pages/chime_video_call_page.dart';
import 'package:flutter_assessment/features/users/presentation/bloc/users_bloc.dart';

class UsersPage extends StatelessWidget {
  const UsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.video_call),
            tooltip: 'Join Video Call',
            onPressed: () => _navigateToVideoCall(context),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_active),
            tooltip: 'Mock incoming call',
            onPressed: () async {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BlocProvider<VideoCallBloc>(
                    create: (_) => VideoCallBloc(
                      joinCallUseCase: serviceLocator(),
                      repository: serviceLocator(),
                    )..add(const VideoCallInitializeRequested()),
                    child: const ChimeVideoCallPage(meetingId: 'incoming-mock-123'),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<UsersBloc, UsersState>(
        builder: (context, state) {
          switch (state.status) {
            case UsersStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case UsersStatus.failure:
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(state.errorMessage ?? 'Failed to load users'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => context.read<UsersBloc>().add(const UsersRequested()),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            case UsersStatus.success:
              return RefreshIndicator(
                onRefresh: () async {
                  context.read<UsersBloc>().add(const UsersRequested());
                },
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: state.users.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final user = state.users[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: NetworkImage(user.avatarUrl),
                        onBackgroundImageError: (_, __) {},
                      ),
                      title: Text(user.name),
                    );
                  },
                ),
              );
            case UsersStatus.initial:
              context.read<UsersBloc>().add(const UsersRequested());
              return const SizedBox.shrink();
          }
        },
      ),
    );
  }

  void _navigateToVideoCall(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<VideoCallBloc>(
          create: (_) => VideoCallBloc(
            joinCallUseCase: serviceLocator(),
            repository: serviceLocator(),
          ),
          child: const ChimeVideoCallPage(meetingId: 'test-meeting-123'),
        ),
      ),
    );
  }
}


