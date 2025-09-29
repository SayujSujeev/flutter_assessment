import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_assessment/core/errors/failures.dart';
import 'package:flutter_assessment/features/video_call/domain/repositories/video_call_repository.dart';
import 'package:flutter_assessment/features/video_call/domain/usecases/join_call_usecase.dart';
import 'package:flutter_assessment/features/video_call/presentation/bloc/video_call_bloc.dart';

class _FakeVideoCallRepo implements VideoCallRepository {
  @override
  Future<Either<Failure, void>> initialize() async => const Right(null);

  @override
  Future<Either<Failure, void>> joinChannel({required String channelName, String? token}) async =>
      const Right(null);

  @override
  Future<Either<Failure, void>> leaveChannel() async => const Right(null);

  @override
  Future<Either<Failure, void>> toggleMute() async {
    _isMuted = !_isMuted;
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> toggleVideo() async {
    _isVideoEnabled = !_isVideoEnabled;
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> toggleScreenShare() async {
    _isScreenSharing = !_isScreenSharing;
    return const Right(null);
  }

  bool _isMuted = false;
  bool _isVideoEnabled = true;
  bool _isScreenSharing = false;

  @override
  bool get isMuted => _isMuted;

  @override
  bool get isVideoEnabled => _isVideoEnabled;

  @override
  bool get isScreenSharing => _isScreenSharing;

  @override
  Stream<int> get remoteUserStream => Stream<int>.value(1);

  @override
  Future<void> dispose() async {}
}

void main() {
  group('VideoCallBloc', () {
    late VideoCallRepository repository;
    late JoinCallUseCase useCase;

    setUp(() {
      repository = _FakeVideoCallRepo();
      useCase = JoinCallUseCase(repository);
    });

    blocTest<VideoCallBloc, VideoCallState>(
      'emits [initializing, initialized] on initialize',
      build: () => VideoCallBloc(joinCallUseCase: useCase, repository: repository),
      act: (VideoCallBloc bloc) => bloc.add(const VideoCallInitializeRequested()),
      expect: () => <VideoCallState>[
        const VideoCallState(status: VideoCallStatus.initializing),
        const VideoCallState(status: VideoCallStatus.initialized),
        const VideoCallState(status: VideoCallStatus.initialized, remoteUid: 1),
      ],
    );

    blocTest<VideoCallBloc, VideoCallState>(
      'toggles mute state',
      build: () => VideoCallBloc(joinCallUseCase: useCase, repository: repository),
      act: (VideoCallBloc bloc) => bloc.add(const VideoCallToggleMuteRequested()),
      expect: () => <VideoCallState>[
        const VideoCallState(status: VideoCallStatus.initial, isMuted: true),
      ],
    );
  });
}
