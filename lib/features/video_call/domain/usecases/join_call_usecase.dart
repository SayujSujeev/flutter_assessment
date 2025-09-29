import 'package:dartz/dartz.dart';
import 'package:flutter_assessment/core/errors/failures.dart';
import 'package:flutter_assessment/features/video_call/domain/repositories/video_call_repository.dart';

class JoinCallUseCase {
  final VideoCallRepository repository;
  JoinCallUseCase(this.repository);

  Future<Either<Failure, void>> call({required String channelName, String? token}) =>
      repository.joinChannel(channelName: channelName, token: token);
}
