import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';

class CallNotificationService {
  CallNotificationService(this._plugin, this._navigatorKey);

  final FlutterLocalNotificationsPlugin _plugin;
  final GlobalKey<NavigatorState> _navigatorKey;

  static const AndroidNotificationChannel _incomingCallChannel = AndroidNotificationChannel(
    'incoming_calls',
    'Incoming Calls',
    description: 'Notifications for incoming calls',
    importance: Importance.max,
    playSound: true,
    showBadge: true,
  );

  Future<void> initialize() async {
    const AndroidInitializationSettings androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosInit = DarwinInitializationSettings();
    final InitializationSettings initSettings = InitializationSettings(android: androidInit, iOS: iosInit);

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        final String? meetingId = response.payload;
        if (meetingId != null && _navigatorKey.currentState != null) {
          _navigatorKey.currentState!.pushNamed('/videoCall', arguments: meetingId);
        }
      },
    );

    await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(_incomingCallChannel);
  }

  Future<void> showMockIncomingCall({required String meetingId}) async {
    final AndroidNotificationDetails android = AndroidNotificationDetails(
      _incomingCallChannel.id,
      _incomingCallChannel.name,
      channelDescription: _incomingCallChannel.description,
      category: AndroidNotificationCategory.call,
      fullScreenIntent: true,
      priority: Priority.max,
      importance: Importance.max,
      icon: '@mipmap/ic_launcher',
    );
    const DarwinNotificationDetails ios = DarwinNotificationDetails(
      interruptionLevel: InterruptionLevel.timeSensitive,
    );
    final NotificationDetails details = NotificationDetails(android: android, iOS: ios);
    await _plugin.show(1001, 'Incoming video call', 'Tap to join meeting', details, payload: meetingId);
  }
}


