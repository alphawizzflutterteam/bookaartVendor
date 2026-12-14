import 'dart:convert';
import 'dart:math';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/helper/navigator_service.dart';
import 'package:sixvalley_vendor_app/provider/chat_provider.dart';
import 'package:sixvalley_vendor_app/view/screens/chat/chat_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/chat/inbox_screen.dart';

class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin
      _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  /// Pending payload when app was opened from a killed state.
  static String? pendingPayload;

  static Future<void> initialize() async {
    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: AndroidInitializationSettings("@mipmap/ic_launcher"),
      iOS: DarwinInitializationSettings(),
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse:
          (NotificationResponse notificationResponse) {
        final payload = notificationResponse.payload;
        if (payload != null && payload.isNotEmpty) {
          handlePayload(payload);
        }
      },
    );

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'default_notification_channel',
      'BookaArt',
      description: 'This channel is used for important notifications.',
      importance: Importance.high,
    );

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        openFromRemoteMessage(message, deferIfNavigatorMissing: true);
      }
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      display(message);
      _refreshChatUnreadIfNeeded(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      openFromRemoteMessage(message);
    });
  }

  static Future<void> display(RemoteMessage message) async {
    try {
      final id = Random().nextInt(100000);
      final payload = encodePayload(message.data);

      const NotificationDetails notificationDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          'default_notification_channel',
          'BookaArt',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        ),
        iOS: DarwinNotificationDetails(),
      );

      await _flutterLocalNotificationsPlugin.show(
        id,
        message.notification?.title ?? message.data['title']?.toString(),
        message.notification?.body ?? message.data['body']?.toString(),
        notificationDetails,
        payload: payload,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Notification Error >>> $e');
      }
    }
  }

  static void _refreshChatUnreadIfNeeded(RemoteMessage message) {
    final data = <String, dynamic>{};
    message.data.forEach((key, value) {
      data[key] = value?.toString();
    });
    if (!_isChatNotification(data)) return;

    final context = navigatorKey.currentContext;
    if (context == null) return;
    try {
      final chat = Provider.of<ChatProvider>(context, listen: false);
      chat.bumpUnread();
      chat.getUnreadCount();
    } catch (_) {}
  }

  static String encodePayload(Map<String, dynamic> data) {
    final map = <String, dynamic>{};
    data.forEach((key, value) {
      map[key] = value?.toString();
    });
    return jsonEncode(map);
  }

  static void openFromRemoteMessage(
    RemoteMessage message, {
    bool deferIfNavigatorMissing = false,
  }) {
    final payload = encodePayload(message.data);
    handlePayload(payload, deferIfNavigatorMissing: deferIfNavigatorMissing);
  }

  static void handlePayload(
    String payload, {
    bool deferIfNavigatorMissing = false,
  }) {
    if (kDebugMode) {
      print('=== Notification payload === $payload');
    }

    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      if (deferIfNavigatorMissing || pendingPayload == null) {
        pendingPayload = payload;
      }
      return;
    }

    _navigateFromPayload(navigator, payload);
  }

  /// Call after Dashboard is ready to consume a cold-start notification.
  static void consumePendingPayload() {
    final payload = pendingPayload;
    if (payload == null || payload.isEmpty) return;
    pendingPayload = null;
    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      pendingPayload = payload;
      return;
    }
    _navigateFromPayload(navigator, payload);
  }

  static void _navigateFromPayload(NavigatorState navigator, String payload) {
    Map<String, dynamic> data = {};
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map) {
        data = decoded.map((k, v) => MapEntry(k.toString(), v));
      }
    } catch (_) {
      // Legacy numeric / plain payloads
      final asInt = int.tryParse(payload);
      if (asInt != null) {
        // Old order_id-only payload — open inbox as safe fallback for chat apps
        navigator.push(
          CupertinoPageRoute(builder: (_) => const InboxScreen()),
        );
        return;
      }
    }

    if (_isChatNotification(data)) {
      final userId = _extractUserId(data);
      final name = _extractUserName(data);
      final image = data['user_image']?.toString() ??
          data['image']?.toString() ??
          data['sender_image']?.toString();

      if (userId != null) {
        navigator.push(
          CupertinoPageRoute(
            builder: (_) => ChatScreen(
              userId: userId,
              name: name ?? '',
              userImage: image,
            ),
          ),
        );
      } else {
        navigator.push(
          CupertinoPageRoute(builder: (_) => const InboxScreen()),
        );
      }
      return;
    }

    // Non-chat notifications with a user_id still open that chat.
    final userId = _extractUserId(data);
    if (userId != null) {
      navigator.push(
        CupertinoPageRoute(
          builder: (_) => ChatScreen(
            userId: userId,
            name: _extractUserName(data) ?? '',
          ),
        ),
      );
    }
  }

  static bool _isChatNotification(Map<String, dynamic> data) {
    final type = (data['type'] ??
            data['notification_type'] ??
            data['click_action'] ??
            data['event'] ??
            '')
        .toString()
        .toLowerCase();
    if (type.contains('chat') ||
        type.contains('message') ||
        type.contains('conversation') ||
        type.contains('vendor_chat')) {
      return true;
    }

    final title = (data['title'] ?? '').toString().toLowerCase();
    final body = (data['body'] ?? data['description'] ?? '').toString().toLowerCase();
    if (title.contains('message') ||
        title.contains('chat') ||
        body.contains('message') ||
        body.contains('replied') ||
        body.contains('reply')) {
      return true;
    }

    final hasUser = _extractUserId(data) != null;
    final hasOrder = (data['order_id'] ?? data['booking_id'])
            ?.toString()
            .trim()
            .isNotEmpty ==
        true;
    return hasUser && !hasOrder;
  }

  static int? _extractUserId(Map<String, dynamic> data) {
    final keys = [
      'user_id',
      'sender_id',
      'customer_id',
      'from_user_id',
      'from_id',
      'chat_user_id',
      'userId',
    ];
    for (final key in keys) {
      final raw = data[key];
      if (raw == null) continue;
      final id = int.tryParse(raw.toString());
      if (id != null && id > 0) return id;
    }
    return null;
  }

  static String? _extractUserName(Map<String, dynamic> data) {
    final keys = [
      'name',
      'user_name',
      'sender_name',
      'customer_name',
      'from_name',
      'title',
    ];
    for (final key in keys) {
      final raw = data[key]?.toString().trim();
      if (raw != null && raw.isNotEmpty) return raw;
    }
    return null;
  }
}
