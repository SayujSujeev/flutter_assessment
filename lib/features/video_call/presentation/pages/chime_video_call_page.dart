import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import 'package:flutter_assessment/features/video_call/data/repositories/chime_repository_impl.dart';
import 'package:flutter_assessment/features/video_call/presentation/bloc/video_call_bloc.dart';

class ChimeVideoCallPage extends StatefulWidget {
  final String meetingId;

  const ChimeVideoCallPage({super.key, required this.meetingId});

  @override
  State<ChimeVideoCallPage> createState() => _ChimeVideoCallPageState();
}

class _ChimeVideoCallPageState extends State<ChimeVideoCallPage> {
  final RTCVideoRenderer _localRenderer = RTCVideoRenderer();
  final RTCVideoRenderer _remoteRenderer = RTCVideoRenderer();

  @override
  void initState() {
    super.initState();
    _initRenderers();
    context.read<VideoCallBloc>().add(const VideoCallInitializeRequested());
  }

  Future<void> _initRenderers() async {
    await _localRenderer.initialize();
    await _remoteRenderer.initialize();
  }

  @override
  void dispose() {
    _localRenderer.dispose();
    _remoteRenderer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black87,
        title: Text('Meeting: ${widget.meetingId}'),
        actions: <Widget>[
          IconButton(
            onPressed: () {
              context.read<VideoCallBloc>().add(const VideoCallLeaveRequested());
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.call_end, color: Colors.red),
          ),
        ],
      ),
      body: BlocConsumer<VideoCallBloc, VideoCallState>(
        listener: (BuildContext context, VideoCallState state) {
          if (state.status == VideoCallStatus.initialized) {
            context.read<VideoCallBloc>().add(
                  VideoCallJoinRequested(
                    channelName: widget.meetingId,
                  ),
                );
          } else if (state.status == VideoCallStatus.error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage ?? 'Error occurred')),
            );
          }

          // Update renderers when streams change
          final ChimeRepositoryImpl repository = context.read<VideoCallBloc>().repository as ChimeRepositoryImpl;
          if (repository.localStream != null && _localRenderer.srcObject == null) {
            _localRenderer.srcObject = repository.localStream;
          }
        },
        builder: (BuildContext context, VideoCallState state) {
          if (state.status == VideoCallStatus.initializing || state.status == VideoCallStatus.joining) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 16),
                  Text('Connecting...', style: TextStyle(color: Colors.white)),
                ],
              ),
            );
          }

          final ChimeRepositoryImpl repository = context.read<VideoCallBloc>().repository as ChimeRepositoryImpl;

          return Stack(
            children: <Widget>[
              if (state.remoteUid != null && state.remoteUid! > 0)
                StreamBuilder<MediaStream?>(
                  stream: repository.remoteMediaStream,
                  builder: (BuildContext context, AsyncSnapshot<MediaStream?> snapshot) {
                    if (snapshot.hasData && snapshot.data != null) {
                      if (_remoteRenderer.srcObject != snapshot.data) {
                        _remoteRenderer.srcObject = snapshot.data;
                      }
                      return RTCVideoView(
                        _remoteRenderer,
                        objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                      );
                    }
                    return Container(
                      color: Colors.black,
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(Icons.person_outline, size: 80, color: Colors.white54),
                            SizedBox(height: 16),
                            Text(
                              'Waiting for remote participant...',
                              style: TextStyle(color: Colors.white54),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                )
              else
                Container(
                  color: Colors.black,
                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(Icons.person_outline, size: 80, color: Colors.white54),
                        SizedBox(height: 16),
                        Text(
                          'Waiting for remote participant...',
                          style: TextStyle(color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                ),

              // Local user video (small preview - top right)
              Positioned(
                right: 16,
                top: 16,
                child: Container(
                  width: 120,
                  height: 160,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 2),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withOpacity(0.5),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: state.isVideoEnabled
                        ? RTCVideoView(
                            _localRenderer,
                            mirror: true,
                            objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                          )
                        : Container(
                            color: Colors.grey[900],
                            child: const Icon(
                              Icons.videocam_off,
                              color: Colors.white54,
                              size: 40,
                            ),
                          ),
                  ),
                ),
              ),

              // Meeting info overlay (top left)
              Positioned(
                left: 16,
                top: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(Icons.videocam, color: Colors.white, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        state.remoteUid != null && state.remoteUid! > 0 ? '2 participants' : '1 participant',
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),

              // Control buttons (bottom center)
              Positioned(
                bottom: 40,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      _buildControlButton(
                        icon: state.isMuted ? Icons.mic_off : Icons.mic,
                        label: state.isMuted ? 'Unmute' : 'Mute',
                        onPressed: () => context.read<VideoCallBloc>().add(const VideoCallToggleMuteRequested()),
                        isActive: !state.isMuted,
                        color: state.isMuted ? Colors.red : Colors.white,
                      ),
                      _buildControlButton(
                        icon: state.isVideoEnabled ? Icons.videocam : Icons.videocam_off,
                        label: state.isVideoEnabled ? 'Stop Video' : 'Start Video',
                        onPressed: () =>
                            context.read<VideoCallBloc>().add(const VideoCallToggleVideoRequested()),
                        isActive: state.isVideoEnabled,
                        color: state.isVideoEnabled ? Colors.white : Colors.red,
                      ),
                      _buildControlButton(
                        icon: state.isScreenSharing ? Icons.stop_screen_share : Icons.screen_share,
                        label: state.isScreenSharing ? 'Stop Share' : 'Share',
                        onPressed: () =>
                            context.read<VideoCallBloc>().add(const VideoCallToggleScreenShareRequested()),
                        isActive: state.isScreenSharing,
                        color: state.isScreenSharing ? Colors.green : Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required bool isActive,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? Colors.white.withOpacity(0.2) : Colors.red.withOpacity(0.2),
            border: Border.all(color: color, width: 2),
          ),
          child: IconButton(
            onPressed: onPressed,
            icon: Icon(icon, color: color),
            iconSize: 28,
            padding: const EdgeInsets.all(12),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 10),
        ),
      ],
    );
  }
}
