import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:flutter_assessment/features/video_call/domain/repositories/video_call_repository.dart';
import 'package:flutter_assessment/features/video_call/domain/usecases/join_call_usecase.dart';

part 'video_call_event.dart';
part 'video_call_state.dart';

class VideoCallBloc extends Bloc<VideoCallEvent, VideoCallState> {
  final JoinCallUseCase joinCallUseCase;
  final VideoCallRepository repository;
  StreamSubscription<int>? _remoteUserSub;

  VideoCallBloc({
    required this.joinCallUseCase,
    required this.repository,
  }) : super(const VideoCallState.initial()) {
    on<VideoCallInitializeRequested>(_onInitialize);
    on<VideoCallJoinRequested>(_onJoin);
    on<VideoCallLeaveRequested>(_onLeave);
    on<VideoCallToggleMuteRequested>(_onToggleMute);
    on<VideoCallToggleVideoRequested>(_onToggleVideo);
    on<VideoCallToggleScreenShareRequested>(_onToggleScreenShare);
    on<_VideoCallRemoteUserUpdated>(_onRemoteUserUpdated);
  }

  Future<void> _onInitialize(VideoCallInitializeRequested event, Emitter<VideoCallState> emit) async {
    emit(state.copyWith(status: VideoCallStatus.initializing));
    final result = await repository.initialize();
    result.fold(
      (failure) => emit(state.copyWith(status: VideoCallStatus.error, errorMessage: failure.message)),
      (_) {
        _remoteUserSub = repository.remoteUserStream.listen((uid) {
          add(_VideoCallRemoteUserUpdated(uid));
        });
        emit(state.copyWith(status: VideoCallStatus.initialized));
      },
    );
  }

  Future<void> _onJoin(VideoCallJoinRequested event, Emitter<VideoCallState> emit) async {
    emit(state.copyWith(status: VideoCallStatus.joining));
    final result = await joinCallUseCase(channelName: event.channelName, token: event.token);
    result.fold(
      (failure) => emit(state.copyWith(status: VideoCallStatus.error, errorMessage: failure.message)),
      (_) => emit(state.copyWith(status: VideoCallStatus.joined)),
    );
  }

  Future<void> _onLeave(VideoCallLeaveRequested event, Emitter<VideoCallState> emit) async {
    await repository.leaveChannel();
    await _remoteUserSub?.cancel();
    emit(const VideoCallState.initial());
  }

  Future<void> _onToggleMute(VideoCallToggleMuteRequested event, Emitter<VideoCallState> emit) async {
    await repository.toggleMute();
    emit(state.copyWith(isMuted: repository.isMuted));
  }

  Future<void> _onToggleVideo(VideoCallToggleVideoRequested event, Emitter<VideoCallState> emit) async {
    await repository.toggleVideo();
    emit(state.copyWith(isVideoEnabled: repository.isVideoEnabled));
  }

  Future<void> _onToggleScreenShare(VideoCallToggleScreenShareRequested event, Emitter<VideoCallState> emit) async {
    await repository.toggleScreenShare();
    emit(state.copyWith(isScreenSharing: repository.isScreenSharing));
  }

  void _onRemoteUserUpdated(_VideoCallRemoteUserUpdated event, Emitter<VideoCallState> emit) {
    emit(state.copyWith(remoteUid: event.uid > 0 ? event.uid : null));
  }

  @override
  Future<void> close() async {
    await _remoteUserSub?.cancel();
    await repository.dispose();
    return super.close();
  }
}
