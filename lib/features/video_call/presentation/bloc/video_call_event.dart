part of 'video_call_bloc.dart';

abstract class VideoCallEvent extends Equatable {
  const VideoCallEvent();

  @override
  List<Object?> get props => <Object?>[];
}

class VideoCallInitializeRequested extends VideoCallEvent {
  const VideoCallInitializeRequested();
}

class VideoCallJoinRequested extends VideoCallEvent {
  final String channelName;
  final String? token;
  const VideoCallJoinRequested({required this.channelName, this.token});

  @override
  List<Object?> get props => <Object?>[channelName, token];
}

class VideoCallLeaveRequested extends VideoCallEvent {
  const VideoCallLeaveRequested();
}

class VideoCallToggleMuteRequested extends VideoCallEvent {
  const VideoCallToggleMuteRequested();
}

class VideoCallToggleVideoRequested extends VideoCallEvent {
  const VideoCallToggleVideoRequested();
}

class VideoCallToggleScreenShareRequested extends VideoCallEvent {
  const VideoCallToggleScreenShareRequested();
}

class _VideoCallRemoteUserUpdated extends VideoCallEvent {
  final int uid;
  const _VideoCallRemoteUserUpdated(this.uid);

  @override
  List<Object?> get props => <Object?>[uid];
}
