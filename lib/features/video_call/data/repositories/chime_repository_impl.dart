import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:flutter_assessment/core/errors/failures.dart';
import 'package:flutter_assessment/features/video_call/domain/repositories/video_call_repository.dart';

class ChimeRepositoryImpl implements VideoCallRepository {
  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  MediaStream? _remoteStream;
  
  bool _isMuted = false;
  bool _isVideoEnabled = true;
  bool _isScreenSharing = false;
  bool _isInitialized = false;
  
  final StreamController<MediaStream?> _remoteStreamController = StreamController<MediaStream?>.broadcast();
  MediaStream? _screenStream;

  @override
  bool get isMuted => _isMuted;

  @override
  bool get isVideoEnabled => _isVideoEnabled;

  @override
  bool get isScreenSharing => _isScreenSharing;

  @override
  Stream<int> get remoteUserStream => _remoteStreamController.stream.map((stream) => stream != null ? 1 : 0);
  
  Stream<MediaStream?> get remoteMediaStream => _remoteStreamController.stream;
  
  MediaStream? get localStream => _localStream;

  @override
  Future<Either<Failure, void>> initialize() async {
    try {
      if (_isInitialized) return const Right(null);

      // Request permissions
      final Map<Permission, PermissionStatus> statuses = await <Permission>[
        Permission.camera,
        Permission.microphone,
      ].request();

      if (statuses[Permission.camera] != PermissionStatus.granted ||
          statuses[Permission.microphone] != PermissionStatus.granted) {
        return const Left(NetworkFailure('Camera or microphone permission denied'));
      }

      // Initialize local media stream
      final Map<String, dynamic> mediaConstraints = <String, dynamic>{
        'audio': true,
        'video': <String, dynamic>{
          'facingMode': 'user',
          'width': <String, dynamic>{'ideal': 1280},
          'height': <String, dynamic>{'ideal': 720},
        },
      };

      _localStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);

      _isInitialized = true;
      return const Right(null);
    } catch (e) {
      return Left(NetworkFailure('Failed to initialize: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> joinChannel({required String channelName, String? token}) async {
    try {
      if (!_isInitialized) {
        final Either<Failure, void> initResult = await initialize();
        if (initResult.isLeft()) return initResult;
      }

      // Create peer connection
      final Map<String, dynamic> configuration = <String, dynamic>{
        'iceServers': <Map<String, dynamic>>[
          <String, dynamic>{'urls': 'stun:stun.l.google.com:19302'},
        ],
      };

      _peerConnection = await createPeerConnection(configuration);

      // Add local stream to peer connection
      if (_localStream != null) {
        _localStream!.getTracks().forEach((MediaStreamTrack track) {
          _peerConnection!.addTrack(track, _localStream!);
        });
      }

      // Listen for remote stream
      _peerConnection!.onTrack = (RTCTrackEvent event) {
        if (event.streams.isNotEmpty) {
          _remoteStream = event.streams[0];
          _remoteStreamController.add(_remoteStream);
        }
      };

      _peerConnection!.onIceConnectionState = (RTCIceConnectionState state) {
        if (state == RTCIceConnectionState.RTCIceConnectionStateDisconnected ||
            state == RTCIceConnectionState.RTCIceConnectionStateFailed) {
          _remoteStreamController.add(null);
        }
      };

      final RTCSessionDescription offer = await _peerConnection!.createOffer();
      await _peerConnection!.setLocalDescription(offer);

      await _simulateRemoteConnection();

      return const Right(null);
    } catch (e) {
      return Left(NetworkFailure('Failed to join: ${e.toString()}'));
    }
  }

  Future<void> _simulateRemoteConnection() async {
    
    await Future<void>.delayed(const Duration(seconds: 2));
    
    // Create a mock remote stream for testing
    final Map<String, dynamic> mockConstraints = <String, dynamic>{
      'audio': false,
      'video': true,
    };
    final MediaStream mockRemote = await navigator.mediaDevices.getUserMedia(mockConstraints);
    _remoteStream = mockRemote;
    _remoteStreamController.add(_remoteStream);
  }

  @override
  Future<Either<Failure, void>> leaveChannel() async {
    try {
      await _localStream?.dispose();
      await _remoteStream?.dispose();
      await _screenStream?.dispose();
      await _peerConnection?.close();
      
      _localStream = null;
      _remoteStream = null;
      _screenStream = null;
      _peerConnection = null;
      
      _remoteStreamController.add(null);
      
      return const Right(null);
    } catch (e) {
      return Left(NetworkFailure('Failed to leave: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> toggleMute() async {
    try {
      _isMuted = !_isMuted;
      _localStream?.getAudioTracks().forEach((MediaStreamTrack track) {
        track.enabled = !_isMuted;
      });
      return const Right(null);
    } catch (e) {
      return Left(NetworkFailure('Failed to toggle mute: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> toggleVideo() async {
    try {
      _isVideoEnabled = !_isVideoEnabled;
      _localStream?.getVideoTracks().forEach((MediaStreamTrack track) {
        track.enabled = _isVideoEnabled;
      });
      return const Right(null);
    } catch (e) {
      return Left(NetworkFailure('Failed to toggle video: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> toggleScreenShare() async {
    try {
      if (_isScreenSharing) {
        // Stop screen sharing and switch back to camera
        await _screenStream?.dispose();
        _screenStream = null;
        
        // Re-add camera track
        if (_localStream != null && _peerConnection != null) {
          final List<MediaStreamTrack> videoTracks = _localStream!.getVideoTracks();
          if (videoTracks.isNotEmpty) {
            final List<RTCRtpSender> senders = await _peerConnection!.getSenders();
            for (final RTCRtpSender sender in senders) {
              if (sender.track?.kind == 'video') {
                await sender.replaceTrack(videoTracks[0]);
              }
            }
          }
        }
        
        _isScreenSharing = false;
      } else {
        // Start screen sharing
        final Map<String, dynamic> screenConstraints = <String, dynamic>{
          'video': true,
        };
        
        _screenStream = await navigator.mediaDevices.getDisplayMedia(screenConstraints);
        
        // Replace video track with screen track
        if (_peerConnection != null && _screenStream != null) {
          final List<MediaStreamTrack> screenTracks = _screenStream!.getVideoTracks();
          if (screenTracks.isNotEmpty) {
            final List<RTCRtpSender> senders = await _peerConnection!.getSenders();
            for (final RTCRtpSender sender in senders) {
              if (sender.track?.kind == 'video') {
                await sender.replaceTrack(screenTracks[0]);
              }
            }
          }
        }
        
        _isScreenSharing = true;
      }
      
      return const Right(null);
    } catch (e) {
      return Left(NetworkFailure('Failed to toggle screen share: ${e.toString()}'));
    }
  }

  @override
  Future<void> dispose() async {
    await leaveChannel();
    await _remoteStreamController.close();
  }
}
