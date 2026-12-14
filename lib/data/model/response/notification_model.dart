import 'dart:convert';

class SellerNotificationModel {
  int? id;
  String? title;
  int? userId;
  int? sellerId;
  int? driverId;
  String? description;
  int? notificationCount;
  String? image;
  int? status;
  String? createdAt;
  String? updatedAt;
  int? isRead;
  /// Notification type (e.g. booking, user_vendor_chat, artist_approved).
  String? type;
  /// Extra payload (e.g. {booking_id, booking_number}) used for navigation.
  Map<String, dynamic>? data;

  SellerNotificationModel({
    this.id,
    this.title,
    this.userId,
    this.sellerId,
    this.driverId,
    this.description,
    this.notificationCount,
    this.image,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.isRead,
    this.type,
    this.data,
  });

  bool get unread => (isRead ?? 0) == 0;

  String? get cleanImageUrl {
    if (image == null || image!.trim().isEmpty) return null;
    var url = image!.trim();
    while (url.endsWith('%22') || url.endsWith('"') || url.endsWith("'")) {
      if (url.endsWith('%22')) {
        url = url.substring(0, url.length - 3);
      } else {
        url = url.substring(0, url.length - 1);
      }
    }
    return url.isEmpty ? null : url;
  }

  factory SellerNotificationModel.fromJson(Map<String, dynamic> json) {
    return SellerNotificationModel(
      id: _toInt(json['id']),
      title: json['title']?.toString(),
      userId: _toInt(json['user_id']),
      sellerId: _toInt(json['seller_id']),
      driverId: _toInt(json['driver_id']),
      description: json['description']?.toString(),
      notificationCount: _toInt(json['notification_count']),
      image: json['image']?.toString(),
      status: _toInt(json['status']),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      isRead: _toInt(json['is_read']),
      type: json['type']?.toString(),
      data: _toMap(json['data']),
    );
  }

  static Map<String, dynamic>? _toMap(dynamic value) {
    if (value == null) return null;
    if (value is Map) return Map<String, dynamic>.from(value);
    if (value is String && value.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }
    return null;
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }
}
