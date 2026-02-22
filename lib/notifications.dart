import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> handleBackgroundMessage(RemoteMessage message) async {
  print('Title: ${message.notification?.title}');
  print('Body: ${message.notification?.body}');
}

class Notifications {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel androidChannel = AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important notifications.',
    importance: Importance.max, // رفعتها لـ Max لضمان ظهور الإشعار في الأعلى
  );

  void handleMessage(RemoteMessage message) {
    navigatorKey.currentState?.pushNamed(
      'menuTasks',
      arguments: message,
    );
  }

  Future<void> initLocalNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null) {
          final messageMap = jsonDecode(response.payload!) as Map<String, dynamic>;
          final message = RemoteMessage.fromMap(messageMap);
          handleMessage(message);
        }
      },
    );

    final platform = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    await platform?.createNotificationChannel(androidChannel);
  }

  Future<void> initPushNotifications() async {
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) handleMessage(message);
    });

    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification == null) return;

      flutterLocalNotificationsPlugin.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            androidChannel.id,
            androidChannel.name,
            channelDescription: androidChannel.description,
            icon: '@mipmap/ic_launcher',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        payload: jsonEncode(message.toMap()),
      );
    });

    FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);
  }

  static Future<void> cancel(int id) async {
    try {
      debugPrint("Cancelling notification with ID: $id");
      await flutterLocalNotificationsPlugin.cancel(id);
      debugPrint("Notification cancelled successfully");
    } catch (e) {
      debugPrint("ERROR cancelling notification: $e");
      // Silently catch to prevent crashes
    }
  }

  static Future<void> showScheduledNotification(
      int id, String title, String body, DateTime scheduledDate) async {
    try {
      final delay = scheduledDate.difference(DateTime.now());
      if (delay.isNegative) {
        debugPrint("[Notif] Scheduled time is in the past, skipping");
        return;
      }

      debugPrint("[Notif] Scheduling notification in ${delay.inSeconds}s");

      // Fire-and-forget: don't await this
      Future.delayed(delay, () {
        try {
          debugPrint("[Notif] Showing notification now: $title");
          flutterLocalNotificationsPlugin.show(
            id,
            title,
            body,
            const NotificationDetails(
              android: AndroidNotificationDetails(
                'high_importance_channel',
                'High Importance Notifications',
                importance: Importance.max,
                priority: Priority.high,
              ),
            ),
          );
        } catch (e) {
          debugPrint("[Notif] Error in delayed callback: $e");
        }
      });
    } catch (e) {
      debugPrint("[Notif] Error scheduling: $e");
    }
  }
  static Future<void> initialize() async {
    tz.initializeTimeZones();

    // طلب صلاحية المنبهات الدقيقة (Exact Alarms) برمجياً لمنع خطأ PlatformException
    final platform = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (platform != null) {
      await platform.requestExactAlarmsPermission();
    }

    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      final notif = Notifications();
      await notif.initLocalNotifications();
      await notif.initPushNotifications();

      String? token = await _messaging.getToken();
      print('Firebase Messaging Token: $token');

      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        notif.handleMessage(message);
      });
    }
  }
}