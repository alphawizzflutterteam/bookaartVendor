import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/data/model/body/message_body.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/api_response.dart';
import 'package:sixvalley_vendor_app/data/model/response/vendor_chat_model.dart';
import 'package:sixvalley_vendor_app/data/repository/chat_repo.dart';
import 'package:sixvalley_vendor_app/helper/api_checker.dart';

class ChatProvider extends ChangeNotifier {
  final ChatRepo? chatRepo;
  ChatProvider({required this.chatRepo});

  VendorConversationListModel? _conversationModel;
  VendorConversationListModel? get conversationModel => _conversationModel;

  List<VendorConversation>? get conversations => _conversationModel?.conversations;

  List<VendorChatMessage>? _messageList;
  List<VendorChatMessage>? get messageList => _messageList;

  int _unreadCount = 0;
  int get unreadCount => _unreadCount;
  bool get hasUnreadMessages => _unreadCount > 0;

  bool _isSendButtonActive = false;
  bool get isSendButtonActive => _isSendButtonActive;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSending = false;
  bool get isSending => _isSending;

  int? _activeUserId;
  int? get activeUserId => _activeUserId;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  List<VendorConversation> get filteredConversations {
    final list = conversations ?? [];
    if (_searchQuery.trim().isEmpty) return list;
    final q = _searchQuery.toLowerCase();
    return list
        .where((c) =>
            c.displayName.toLowerCase().contains(q) ||
            c.displayMessage.toLowerCase().contains(q))
        .toList();
  }

  Future<void> getConversations(BuildContext context, int offset,
      {bool reload = false, bool silent = false}) async {
    if (reload && !silent) {
      _conversationModel = null;
      _isLoading = true;
      notifyListeners();
    }

    final apiResponse = await chatRepo!.getConversations(offset);
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      final parsed =
          VendorConversationListModel.fromJson(apiResponse.response!.data);
      if (offset == 1 || _conversationModel == null) {
        _conversationModel = parsed;
      } else {
        _conversationModel!.totalSize = parsed.totalSize;
        _conversationModel!.offset = parsed.offset;
        _conversationModel!.conversations ??= [];
        _conversationModel!.conversations!.addAll(parsed.conversations ?? []);
      }
    } else if (!silent) {
      ApiChecker.checkApi(apiResponse);
    }

    _isLoading = false;
    // Keep home chat badge in sync with conversation unread totals.
    final conversationCount = (conversations ?? []).fold<int>(
      0,
      (sum, c) => sum + (c.unreadCount ?? 0),
    );
    if (conversationCount > _unreadCount) {
      _unreadCount = conversationCount;
    }
    notifyListeners();
  }

  Future<void> getUnreadCount() async {
    final apiResponse = await chatRepo!.getUnreadCount();
    int apiCount = 0;
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      apiCount = _parseUnreadCount(apiResponse.response!.data);
    }

    final conversationCount = (conversations ?? []).fold<int>(
      0,
      (sum, c) => sum + (c.unreadCount ?? 0),
    );

    _unreadCount =
        apiCount > conversationCount ? apiCount : conversationCount;
    notifyListeners();
  }

  int _parseUnreadCount(dynamic data) {
    if (data == null) return 0;
    if (data is num) return data.toInt();
    if (data is String) return int.tryParse(data.trim()) ?? 0;
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      if (map['data'] != null && map['data'] is! num) {
        final nested = _parseUnreadCount(map['data']);
        if (nested > 0) return nested;
      }
      final raw = map['unread_count'] ??
          map['unread'] ??
          map['count'] ??
          map['total'] ??
          map['data'];
      return _parseUnreadCount(raw);
    }
    return 0;
  }

  void bumpUnread([int by = 1]) {
    if (by <= 0) return;
    _unreadCount += by;
    notifyListeners();
  }

  void setUnreadCount(int count) {
    _unreadCount = count < 0 ? 0 : count;
    notifyListeners();
  }

  Future<void> getMessages(
    int userId,
    int offset, {
    bool reload = false,
    bool silent = false,
    bool markRead = true,
  }) async {
    _activeUserId = userId;
    if (!silent && (reload || offset == 1)) {
      _messageList = null;
      notifyListeners();
    }

    final previousLastId =
        _messageList != null && _messageList!.isNotEmpty
            ? _messageList!.last.id
            : null;

    final apiResponse = await chatRepo!.getConversation(userId, offset);
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      final parsed =
          VendorConversationDetailModel.fromJson(apiResponse.response!.data);
      final messages = _sortMessages(parsed.messages ?? []);
      if (offset == 1 || _messageList == null || reload) {
        _messageList = messages;
      } else {
        _messageList!.addAll(messages);
        _messageList = _sortMessages(_messageList!);
      }

      final hasNewMessages = messages.isNotEmpty &&
          messages.last.id != null &&
          messages.last.id != previousLastId;

      if (offset == 1 && (markRead || (silent && hasNewMessages))) {
        await markAsRead(userId);
      }
    } else if (!silent) {
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
  }

  List<VendorChatMessage> _sortMessages(List<VendorChatMessage> messages) {
    final sorted = List<VendorChatMessage>.from(messages);
    sorted.sort((a, b) {
      final aDate =
          DateTime.tryParse(a.createdAt ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate =
          DateTime.tryParse(b.createdAt ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
      return aDate.compareTo(bDate);
    });
    return sorted;
  }

  Future<void> markAsRead(int userId) async {
    await chatRepo!.markAsRead(userId);
    if (_conversationModel?.conversations != null) {
      for (final c in _conversationModel!.conversations!) {
        if (c.userId == userId) {
          c.unreadCount = 0;
          break;
        }
      }
    }
    await getUnreadCount();
    notifyListeners();
  }

  Future<ApiResponse> sendTextMessage(
      int userId, String message, BuildContext context) async {
    _isSending = true;
    notifyListeners();

    final body = MessageBody(
      userId: userId,
      message: message,
      messageType: 'text',
    );
    final apiResponse = await chatRepo!.sendTextMessage(body);

    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      await getMessages(userId, 1, reload: true);
      getConversations(context, 1, reload: true);
    } else {
      ApiChecker.checkApi(apiResponse);
    }

    _isSending = false;
    _isSendButtonActive = false;
    notifyListeners();
    return apiResponse;
  }

  Future<ApiResponse> sendAttachment({
    required int userId,
    required String messageType,
    required String filePath,
    required BuildContext context,
  }) async {
    _isSending = true;
    notifyListeners();

    final apiResponse = await chatRepo!.sendAttachment(
      userId: userId,
      messageType: messageType,
      filePath: filePath,
    );

    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      await getMessages(userId, 1, reload: true);
      getConversations(context, 1, reload: true);
    } else {
      ApiChecker.checkApi(apiResponse);
    }

    _isSending = false;
    notifyListeners();
    return apiResponse;
  }

  Future<bool> deleteConversation(int userId, BuildContext context) async {
    final apiResponse = await chatRepo!.deleteConversation(userId);
    if (apiResponse.response != null &&
        (apiResponse.response!.statusCode == 200 ||
            apiResponse.response!.statusCode == 204)) {
      _conversationModel?.conversations
          ?.removeWhere((c) => c.userId == userId);
      if (_activeUserId == userId) {
        _messageList = [];
        _activeUserId = null;
      }
      notifyListeners();
      getConversations(context, 1, reload: true);
      return true;
    }
    ApiChecker.checkApi(apiResponse);
    return false;
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleSendButtonActivity() {
    _isSendButtonActive = !_isSendButtonActive;
    notifyListeners();
  }

  void resetMessages() {
    _messageList = null;
    _activeUserId = null;
    notifyListeners();
  }

  // Legacy aliases used by older widgets — redirect to vendor chat APIs.
  Future<void> getChatList(BuildContext context, int offset,
          {bool reload = false}) =>
      getConversations(context, offset, reload: reload);

  Future<void> getMessageList(int? id, int offset) =>
      getMessages(id ?? 0, offset, reload: offset == 1);

  VendorConversationListModel? get chatModel => _conversationModel;

  /// Legacy shim — old widgets checked `chatList == null` while loading.
  List<VendorConversation>? get chatList =>
      _conversationModel == null ? null : _conversationModel!.conversations;
}
