class ChimeConfig {

  static const String meetingId = 'test-meeting-123';
  static const String attendeeId = 'attendee-001';
  
  static const Map<String, dynamic> mockMeetingResponse = <String, dynamic>{
    'Meeting': <String, dynamic>{
      'MeetingId': 'test-meeting-123',
      'MediaPlacement': <String, dynamic>{
        'AudioHostUrl': 'mock-audio-host.example.com',
        'SignalingUrl': 'wss://mock-signaling.example.com',
        'TurnControlUrl': 'https://mock-turn.example.com',
      },
    },
    'Attendee': <String, dynamic>{
      'AttendeeId': 'attendee-001',
      'JoinToken': 'mock-join-token-12345',
    },
  };
}
