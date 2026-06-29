import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;

import 'api_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await PushNotificationService.ensureFirebaseReady();
  } catch (_) {}
}

class PushNotificationService {
  PushNotificationService._();

  static FirebaseMessaging get _messaging => FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  static final StreamController<RemoteMessage> _foregroundMessageController =
      StreamController<RemoteMessage>.broadcast();

  static const AndroidNotificationChannel _androidChannel =
      AndroidNotificationChannel(
        'pinesphere_erp_updates',
        'Pinesphere ERP Updates',
        description: 'Student, parent, trainer, and admin ERP alerts.',
        importance: Importance.high,
      );

  static bool _initialized = false;
  static bool _firebaseUnavailable = false;

  static Future<void> initialize() async {
    if (_initialized || _firebaseUnavailable) return;

    try {
      await ensureFirebaseReady();
      await _requestPermission();
      await _setupLocalNotifications();

      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      FirebaseMessaging.onMessage.listen((message) {
        _foregroundMessageController.add(message);
        unawaited(_showForegroundNotification(message));
      });

      _initialized = true;
    } catch (error) {
      _firebaseUnavailable = true;
      if (kDebugMode) {
        debugPrint('Push notifications disabled: $error');
      }
    }
  }

  static Future<void> ensureFirebaseReady() async {
    if (Firebase.apps.isNotEmpty) return;
    await Firebase.initializeApp();
  }

  static Future<NotificationSettings> _requestPermission() {
    return _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );
  }

  static Future<void> _setupLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(settings);

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.createNotificationChannel(_androidChannel);
  }

  static Future<String?> getDeviceToken() async {
    if (_firebaseUnavailable) return null;

    try {
      await ensureFirebaseReady();
      return _messaging.getToken();
    } catch (error) {
      debugPrint('Unable to read push notification token: $error');
      return null;
    }
  }

  static Stream<String> get tokenRefreshes => _messaging.onTokenRefresh;

  static Stream<RemoteMessage> get foregroundMessages =>
      _foregroundMessageController.stream;

  static Future<void> registerDeviceWithBackend({
    String? accessToken,
    String? userId,
    String? role,
  }) async {
    final token = await getDeviceToken();
    if (token == null || token.isEmpty) return;

    try {
      final headers = {
        ...ApiService.headers,
        if (accessToken != null && accessToken.isNotEmpty)
          'Authorization': 'Bearer $accessToken',
      };

      await http
          .post(
            Uri.parse('${ApiService.baseUrl}/push/register'),
            headers: headers,
            body: jsonEncode({
              'token': token,
              'platform': _platformName,
              if (userId != null && userId.isNotEmpty) 'user_id': userId,
              if (role != null && role.isNotEmpty) 'role': role,
            }),
          )
          .timeout(const Duration(seconds: 10));

      tokenRefreshes.listen((newToken) {
        unawaited(
          _registerRefreshedToken(
            token: newToken,
            accessToken: accessToken,
            userId: userId,
            role: role,
          ),
        );
      });
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Unable to register push token: $error');
      }
    }
  }

  static Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    final androidDetails = AndroidNotificationDetails(
      _androidChannel.id,
      _androidChannel.name,
      channelDescription: _androidChannel.description,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const iosDetails = DarwinNotificationDetails();
    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      details,
      payload: message.data.toString(),
    );
  }

  static Future<void> _registerRefreshedToken({
    required String token,
    String? accessToken,
    String? userId,
    String? role,
  }) async {
    try {
      final headers = {
        ...ApiService.headers,
        if (accessToken != null && accessToken.isNotEmpty)
          'Authorization': 'Bearer $accessToken',
      };

      await http
          .post(
            Uri.parse('${ApiService.baseUrl}/push/register'),
            headers: headers,
            body: jsonEncode({
              'token': token,
              'platform': _platformName,
              if (userId != null && userId.isNotEmpty) 'user_id': userId,
              if (role != null && role.isNotEmpty) 'role': role,
            }),
          )
          .timeout(const Duration(seconds: 10));
    } catch (_) {}
  }

  static String get _platformName {
    if (kIsWeb) return 'web';

    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      TargetPlatform.macOS => 'macos',
      TargetPlatform.windows => 'windows',
      TargetPlatform.linux => 'linux',
      TargetPlatform.fuchsia => 'fuchsia',
    };
  }
}
