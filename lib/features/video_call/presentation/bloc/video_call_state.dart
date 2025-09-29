part of 'video_call_bloc.dart';

enum VideoCallStatus { initial, initializing, initialized, joining, joined, error }

class VideoCallState extends Equatable {
  final VideoCallStatus status;
  final int? remoteUid;
  final bool isMuted;
  final bool isVideoEnabled;
  final bool isScreenSharing;
  final String? errorMessage;

  const VideoCallState({
    required this.status,
    this.remoteUid,
    this.isMuted = false,
    this.isVideoEnabled = true,
    this.isScreenSharing = false,
    this.errorMessage,
  });

  const VideoCallState.initial()
      : this(
          status: VideoCallStatus.initial,
        );

  VideoCallState copyWith({
    VideoCallStatus? status,
    int? remoteUid,
    bool? isMuted,
    bool? isVideoEnabled,
    bool? isScreenSharing,
    String? errorMessage,
  }) =>
      VideoCallState(
        status: status ?? this.status,
        remoteUid: remoteUid,
        isMuted: isMuted ?? this.isMuted,
        isVideoEnabled: isVideoEnabled ?? this.isVideoEnabled,
        isScreenSharing: isScreenSharing ?? this.isScreenSharing,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => <Object?>[status, remoteUid, isMuted, isVideoEnabled, isScreenSharing, errorMessage];
}
