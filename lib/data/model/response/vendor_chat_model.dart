import 'package:sixvalley_vendor_app/data/model/response/chat_model.dart';

class VendorConversationListModel {
  int? totalSize;
  String? limit;
  String? offset;
  List<VendorConversation>? conversations;

  VendorConversationListModel({
    this.totalSize,
    this.limit,
    this.offset,
    this.conversations,
  });

  factory VendorConversationListModel.fromJson(dynamic raw) {
    final json = raw is Map<String, dynamic>
        ? (raw['data'] is Map<String, dynamic> ? raw['data'] : raw)
        : <String, dynamic>{};
    final list = _parseList(Map<String, dynamic>.from(json));
    return VendorConversationListModel(
      totalSize: _parseInt(json['total_size'] ?? json['totalSize']),
      limit: json['limit']?.toString(),
      offset: json['offset']?.toString(),
      conversations: list
          .map((e) => VendorConversation.fromJson(
              Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  static List<dynamic> _parseList(Map<String, dynamic> json) {
    final data = json['conversations'] ??
        json['chat'] ??
        json['data'] ??
        json['conversation_list'];
    if (data is List) return data;
    return [];
  }
}

class VendorConversation {
  int? id;
  int? userId;
  String? lastMessage;
  String? message;
  String? messageType;
  String? attachment;
  int? unreadCount;
  String? createdAt;
  String? updatedAt;
  Customer? user;
  Customer? customer;

  VendorConversation({
    this.id,
    this.userId,
    this.lastMessage,
    this.message,
    this.messageType,
    this.attachment,
    this.unreadCount,
    this.createdAt,
    this.updatedAt,
    this.user,
    this.customer,
  });

  factory VendorConversation.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'] ?? json['customer'];
    final customer =
        userJson != null ? Customer.fromJson(userJson) : null;

    final lastMsgObj = json['last_message'] ??
        json['latest_message'] ??
        json['message'] ??
        json['lastMessage'];
    final lastMsgMap = _asMap(lastMsgObj);
    final lastMsgText = _extractMessageText(lastMsgObj) ??
        _extractMessageText(json['last_message_text']);

    return VendorConversation(
      id: _parseInt(json['id'] ?? json['conversation_id']),
      userId: _parseInt(
        json['user_id'] ?? userJson?['id'] ?? lastMsgMap?['user_id'],
      ),
      lastMessage: lastMsgText,
      message: lastMsgText,
      messageType: json['message_type']?.toString() ??
          lastMsgMap?['message_type']?.toString(),
      attachment: json['attachment']?.toString() ??
          lastMsgMap?['attachment']?.toString(),
      unreadCount: _parseInt(json['unread_count'] ?? json['unread']),
      createdAt: (json['updated_at'] ??
              json['created_at'] ??
              lastMsgMap?['updated_at'] ??
              lastMsgMap?['created_at'])
          ?.toString(),
      updatedAt: (json['updated_at'] ?? lastMsgMap?['updated_at'])?.toString(),
      user: customer,
      customer: customer,
    );
  }

  String get displayMessage {
    final type = messageType?.toLowerCase();
    if (type == 'image') return '📷 Image';
    if (type == 'pdf') return '📄 PDF';
    final text = (lastMessage ?? message ?? '').trim();
    if (text.isNotEmpty) return text;
    return '';
  }

  String get displayName {
    final c = user ?? customer;
    if (c == null) return 'User';
    return '${c.fName ?? ''} ${c.lName ?? ''}'.trim().isEmpty
        ? 'User'
        : '${c.fName ?? ''} ${c.lName ?? ''}'.trim();
  }
}

class VendorConversationDetailModel {
  int? totalSize;
  String? limit;
  String? offset;
  VendorConversation? conversation;
  List<VendorChatMessage>? messages;

  VendorConversationDetailModel({
    this.totalSize,
    this.limit,
    this.offset,
    this.conversation,
    this.messages,
  });

  factory VendorConversationDetailModel.fromJson(dynamic raw) {
    final json = raw is Map<String, dynamic>
        ? (raw['data'] is Map<String, dynamic> ? raw['data'] : raw)
        : <String, dynamic>{};
    final messageList = json['messages'] ??
        json['message'] ??
        json['data'] ??
        (json['conversation'] is Map
            ? (json['conversation'] as Map)['messages']
            : null);

    return VendorConversationDetailModel(
      totalSize: _parseInt(json['total_size'] ?? json['totalSize']),
      limit: json['limit']?.toString(),
      offset: json['offset']?.toString(),
      conversation: json['conversation'] != null
          ? VendorConversation.fromJson(
              Map<String, dynamic>.from(json['conversation']))
          : null,
      messages: messageList is List
          ? messageList
              .map((e) => VendorChatMessage.fromJson(
                  Map<String, dynamic>.from(e as Map)))
              .toList()
          : [],
    );
  }
}

class VendorChatMessage {
  int? id;
  int? userId;
  int? vendorId;
  String? message;
  String? messageType;
  String? attachment;
  int? sentByVendor;
  int? sentByCustomer;
  int? sentBySeller;
  int? isRead;
  String? senderType;
  int? senderId;
  String? createdAt;
  String? updatedAt;
  Customer? user;
  Customer? customer;

  VendorChatMessage({
    this.id,
    this.userId,
    this.vendorId,
    this.message,
    this.messageType,
    this.attachment,
    this.sentByVendor,
    this.sentByCustomer,
    this.sentBySeller,
    this.isRead,
    this.senderType,
    this.senderId,
    this.createdAt,
    this.updatedAt,
    this.user,
    this.customer,
  });

  factory VendorChatMessage.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'] ?? json['customer'];
  final sender = json['sender_type'] ??
        json['sender'] ??
        json['sent_by'] ??
        json['message_from'];
    return VendorChatMessage(
      id: _parseInt(json['id']),
      userId: _parseInt(json['user_id']),
      vendorId: _parseInt(json['vendor_id'] ?? json['seller_id']),
      message: json['message']?.toString(),
      messageType: json['message_type']?.toString() ?? 'text',
      attachment: json['attachment']?.toString(),
      sentByVendor: _parseInt(json['sent_by_vendor'] ?? json['is_vendor']),
      sentByCustomer: _parseInt(json['sent_by_customer'] ?? json['is_customer']),
      sentBySeller: _parseInt(json['sent_by_seller'] ?? json['sent_by_vendor']),
      isRead: _parseInt(json['is_read'] ?? json['seen_by_seller']),
      senderType: sender?.toString(),
      senderId: _parseInt(json['sender_id'] ?? json['from_id']),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      user: userJson != null ? Customer.fromJson(userJson) : null,
      customer: userJson != null ? Customer.fromJson(userJson) : null,
    );
  }

  bool isFromVendor({int? currentSellerId}) {
    if (sentByVendor == 1 || sentBySeller == 1) return true;
    if (sentByCustomer == 1) return false;

    final sender = senderType?.toLowerCase().trim();
    if (sender != null && sender.isNotEmpty) {
      if (sender.contains('vendor') ||
          sender.contains('seller') ||
          sender.contains('artist')) {
        return true;
      }
      if (sender.contains('user') ||
          sender.contains('customer') ||
          sender.contains('client')) {
        return false;
      }
    }

    if (currentSellerId != null && senderId != null) {
      return senderId == currentSellerId;
    }

    return false;
  }

  bool get isMe => isFromVendor();

  bool get isImage => messageType == 'image';
  bool get isPdf => messageType == 'pdf';
  bool get isText => !isImage && !isPdf;

  String attachmentUrl(String baseUrl) {
    final value = attachment;
    if (value == null || value.isEmpty) return '';
    if (value.startsWith('http')) return value;
    if (value.startsWith('/')) return '$baseUrl$value';
    return '$baseUrl/storage/app/public/vendor-chat/$value';
  }
}

int? _parseInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  return int.tryParse(value.toString());
}

Map<String, dynamic>? _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

String? _extractMessageText(dynamic value) {
  if (value == null) return null;
  if (value is String) {
    final trimmed = value.trim();
    return trimmed.isNotEmpty ? trimmed : null;
  }
  final map = _asMap(value);
  if (map == null) return null;
  for (final key in ['message', 'text', 'body', 'content']) {
    final text = map[key]?.toString().trim();
    if (text != null && text.isNotEmpty) return text;
  }
  return null;
}
