import 'package:dartz/dartz.dart';
import 'package:flutter_assessment/core/errors/failures.dart';

abstract class VideoCallRepository {
  Future<Either<Failure, void>> initialize();
  Future<Either<Failure, void>> joinChannel({required String channelName, String? token});
  Future<Either<Failure, void>> leaveChannel();
  Future<Either<Failure, void>> toggleMute();
  Future<Either<Failure, void>> toggleVideo();
  Future<Either<Failure, void>> toggleScreenShare();
  bool get isMuted;
  bool get isVideoEnabled;
  bool get isScreenSharing;
  Stream<int> get remoteUserStream;
  Future<void> dispose();
}
