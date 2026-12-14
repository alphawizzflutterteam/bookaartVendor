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
    );
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }
}
