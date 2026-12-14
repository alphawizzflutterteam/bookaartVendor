import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/chat_provider.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/screens/chat/widget/chat_shimmer.dart';
import 'package:sixvalley_vendor_app/view/screens/chat/widget/message_bubble.dart';
import 'package:sixvalley_vendor_app/view/screens/chat/widget/send_message_widget.dart';

class ChatScreen extends StatefulWidget {
  final String name;
  final int userId;
  final String? userImage;

  const ChatScreen({
    Key? key,
    required this.userId,
    this.name = '',
    this.userImage,
  }) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with WidgetsBindingObserver {
  Timer? _timer;
  StreamSubscription<RemoteMessage>? _fcmSub;
  final ScrollController _scrollController = ScrollController();
  int _previousMessageCount = 0;
  bool _isSilentLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadMessages();
    // Keep chat live while this screen is open.
    _timer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => _loadMessages(silent: true),
    );
    _fcmSub = FirebaseMessaging.onMessage.listen((_) {
      if (mounted) _loadMessages(silent: true);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      _loadMessages(silent: true);
    }
  }

  Future<void> _loadMessages({bool silent = false}) async {
    if (!mounted) return;
    if (silent && _isSilentLoading) return;
    if (silent) _isSilentLoading = true;

    try {
      await Provider.of<ChatProvider>(context, listen: false).getMessages(
        widget.userId,
        1,
        reload: !silent,
        silent: silent,
        markRead: !silent,
      );
      if (mounted) _scrollToBottomIfNeeded();
    } finally {
      if (silent) _isSilentLoading = false;
    }
  }

  void _scrollToBottomIfNeeded({bool force = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final chat = Provider.of<ChatProvider>(context, listen: false);
      final count = chat.messageList?.length ?? 0;
      if (!force && count <= _previousMessageCount) return;
      _previousMessageCount = count;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _fcmSub?.cancel();
    _scrollController.dispose();
    Provider.of<ChatProvider>(context, listen: false).resetMessages();
    super.dispose();
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(getTranslated('delete', context) ?? 'Delete'),
        content: Text(
          getTranslated('delete_chat_confirm', context) ??
              'Delete this conversation permanently?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(getTranslated('cancel', context) ?? 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(getTranslated('delete', context) ?? 'Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final deleted = await Provider.of<ChatProvider>(context, listen: false)
        .deleteConversation(widget.userId, context);
    if (deleted && mounted) {
      Navigator.pop(context);
      showCustomSnackBar(
        getTranslated('chat_deleted_successfully', context) ??
            'Chat deleted successfully',
        context,
        isError: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F8),
      body: Consumer<ChatProvider>(builder: (context, chat, child) {
        if (chat.messageList != null &&
            chat.messageList!.length != _previousMessageCount) {
          _scrollToBottomIfNeeded();
        }

        return Column(
          children: [
            CustomAppBar(
              title: widget.name,
              isAction: true,
              isTooltip: true,
              widget: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.white),
                onPressed: _confirmDelete,
              ),
            ),
            Expanded(
              child: chat.messageList != null
                  ? chat.messageList!.isNotEmpty
                      ? ListView.builder(
                          controller: _scrollController,
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          itemCount: chat.messageList!.length,
                          itemBuilder: (context, index) {
                            return MessageBubble(
                              key: ValueKey(
                                  chat.messageList![index].id ?? index),
                              message: chat.messageList![index],
                              userImage: widget.userImage,
                            );
                          },
                        )
                      : Center(
                          child: Text(
                            getTranslated('type_message_here', context) ??
                                'Start a conversation',
                            style: const TextStyle(
                              color: Color(0xFF9E9E9E),
                              fontSize: 15,
                            ),
                          ),
                        )
                  : const ChatShimmer(),
            ),
            if (chat.isSending)
              const LinearProgressIndicator(
                minHeight: 2,
                color: Color(0xFF6236B8),
              ),
            SendMessageWidget(
              userId: widget.userId,
              onMessageSent: () => _scrollToBottomIfNeeded(force: true),
            ),
          ],
        );
      }),
    );
  }
}
