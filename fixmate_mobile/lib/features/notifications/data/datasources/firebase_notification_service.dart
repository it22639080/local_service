import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/secure_storage_service.dart';
import 'notification_remote_datasource.dart';

class FirebaseNotificationService {
  FirebaseNotificationService._();

  static final _localNotifications = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    try {
      await Firebase.initializeApp();
      await _localNotifications.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        ),
      );
      await FirebaseMessaging.instance.requestPermission();
      FirebaseMessaging.onMessage.listen(_showForegroundNotification);
      _initialized = true;
    } catch (error) {
      debugPrint(
        'Firebase notifications are not configured yet: $error. '
        'Add google-services.json/GoogleService-Info.plist for push delivery.',
      );
    }
  }

  static Future<void> syncToken() async {
    try {
      final accessToken = await SecureStorageService.getAccessToken();
      if (accessToken == null || accessToken.isEmpty) return;
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return;
      await NotificationRemoteDatasource(DioClient()).savePushToken(
        token: token,
        platform: _platform,
      );
    } catch (error) {
      debugPrint('Could not sync Firebase push token: $error');
    }
  }

  static Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    await _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'fixmate_notifications',
          'FixMate Notifications',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: message.data.toString(),
    );
  }

  static String get _platform {
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS => 'ios',
      TargetPlatform.android => 'android',
      _ => 'web',
    };
  }
}
