import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/api_response.dart';
import 'package:sixvalley_vendor_app/data/model/response/notification_model.dart';
import 'package:sixvalley_vendor_app/data/repository/notification_repo.dart';
import 'package:sixvalley_vendor_app/helper/api_checker.dart';

class NotificationProvider extends ChangeNotifier {
  static const String _viewedIdsKey = 'seller_notification_viewed_ids';

  final NotificationRepo? notificationRepo;
  final SharedPreferences? sharedPreferences;

  NotificationProvider({
    required this.notificationRepo,
    required this.sharedPreferences,
  });

  List<SellerNotificationModel> _notifications = [];
  List<SellerNotificationModel> get notifications => _notifications;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Set<String> get _viewedIds =>
      (sharedPreferences?.getStringList(_viewedIdsKey) ?? []).toSet();

  bool isUnread(SellerNotificationModel item) {
    if ((item.isRead ?? 0) == 1) return false;
    if (item.id == null) return true;
    return !_viewedIds.contains('${item.id}');
  }

  bool get hasUnread => _notifications.any(isUnread);

  int get unreadCount => _notifications.where(isUnread).length;

  Future<void> getNotifications({
    bool reload = false,
    bool showError = false,
  }) async {
    if (reload) {
      _isLoading = true;
      notifyListeners();
    }

    final ApiResponse apiResponse = await notificationRepo!.getNotifications();
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      _notifications = _parseList(apiResponse.response!.data);
    } else if (showError) {
      ApiChecker.checkApi(apiResponse);
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Call when user opens the notification screen — clears the red dot.
  Future<void> markAllAsViewed() async {
    if (_notifications.isEmpty) {
      await getNotifications();
    }

    final current = _viewedIds;
    for (final item in _notifications) {
      if (item.id != null) {
        current.add('${item.id}');
        item.isRead = 1;
      }
    }

    final trimmed = current.toList();
    if (trimmed.length > 300) {
      trimmed.removeRange(0, trimmed.length - 300);
    }
    await sharedPreferences?.setStringList(_viewedIdsKey, trimmed);

    final ids = _notifications
        .map((e) => e.id)
        .whereType<int>()
        .toList();
    // Best-effort server sync; local viewed state already clears the dot.
    try {
      await notificationRepo!.markAsRead(ids: ids);
    } catch (_) {}

    notifyListeners();
  }

  List<SellerNotificationModel> _parseList(dynamic data) {
    List<dynamic> raw = [];
    if (data is List) {
      raw = data;
    } else if (data is Map) {
      final nested = data['notifications'] ??
          data['data'] ??
          data['notification'] ??
          data['list'];
      if (nested is List) {
        raw = nested;
      }
    }

    return raw
        .whereType<Map>()
        .map((e) =>
            SellerNotificationModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
