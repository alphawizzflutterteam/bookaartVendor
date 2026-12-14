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
import 'package:sixvalley_vendor_app/view/screens/Subcriptionplans/MyBookingDetails.dart';
import 'package:sixvalley_vendor_app/view/screens/menu/menu_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/order/order_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/wallet/wallet_screen.dart';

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
      final payload = _payloadFromMessage(message);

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

  /// FCM data plus the notification title/body (some pushes carry no data,
  /// so the text is used as a routing fallback).
  static String _payloadFromMessage(RemoteMessage message) {
    final data = <String, dynamic>{...message.data};
    final title = message.notification?.title;
    final body = message.notification?.body;
    if (title != null && (data['title'] == null || '${data['title']}'.isEmpty)) {
      data['title'] = title;
    }
    if (body != null && (data['body'] == null || '${data['body']}'.isEmpty)) {
      data['body'] = body;
    }
    return encodePayload(data);
  }

  static void openFromRemoteMessage(
    RemoteMessage message, {
    bool deferIfNavigatorMissing = false,
  }) {
    final payload = _payloadFromMessage(message);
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

    if (_openTargetScreen(navigator, data)) return;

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

  /// Opens the screen a notification refers to, from its data map (FCM data
  /// or a stored notification's `data`/`type`). Used for notification-list taps.
  static void openFromData(Map<String, dynamic> data) {
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;
    _navigateFromPayload(navigator, encodePayload(data));
  }

  /// Booking / withdraw / account notifications. Returns true if handled.
  static bool _openTargetScreen(
      NavigatorState navigator, Map<String, dynamic> data) {
    final type = (data['type'] ?? data['notification_type'] ?? '')
        .toString()
        .toLowerCase();
    final bookingId = int.tryParse('${data['booking_id'] ?? ''}'.trim());
    final text =
        '${data['title'] ?? ''} ${data['body'] ?? data['description'] ?? ''}'
            .toLowerCase();

    if (type.contains('booking') ||
        (bookingId != null && bookingId > 0) ||
        (type.isEmpty && text.contains('booking'))) {
      if (bookingId != null && bookingId > 0) {
        navigator.push(CupertinoPageRoute(
          builder: (_) => BookingDetailsScreen(bookingId: bookingId),
        ));
      } else {
        navigator.push(CupertinoPageRoute(
          builder: (_) => const OrderScreen(isBacButtonExist: true),
        ));
      }
      return true;
    }

    if (type.contains('withdraw') ||
        (type.isEmpty && text.contains('withdraw'))) {
      navigator.push(
        CupertinoPageRoute(builder: (_) => const WalletScreen()),
      );
      return true;
    }

    if (type == 'artist_approved' || type == 'artist_verified') {
      navigator.push(
        CupertinoPageRoute(builder: (_) => const ProfileMenuScreen()),
      );
      return true;
    }
    return false;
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
