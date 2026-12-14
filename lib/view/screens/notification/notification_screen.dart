import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/notification_model.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/notification/my_notification.dart';
import 'package:sixvalley_vendor_app/provider/notification_provider.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/screens/chat/chat_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/chat/inbox_screen.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({Key? key}) : super(key: key);

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  static const Color _purple = Color(0xFF6236B8);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider =
          Provider.of<NotificationProvider>(context, listen: false);
      await provider.getNotifications(reload: true, showError: true);
      await provider.markAllAsViewed();
    });
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    try {
      final dt = DateTime.parse(raw).toLocal();
      return DateFormat('dd MMM yyyy, hh:mm a').format(dt);
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        title: getTranslated('notification', context) ?? 'Notifications',
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.notifications.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.notifications.isEmpty) {
            return RefreshIndicator(
              color: _purple,
              onRefresh: () =>
                  provider.getNotifications(reload: true, showError: true),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.3),
                  Center(
                    child: Text(
                      getTranslated('no_notification', context) ??
                          'No notifications yet',
                      style: const TextStyle(
                        fontSize: 15,
                        color: Color(0xFF9E9E9E),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            color: _purple,
            onRefresh: () async {
              await provider.getNotifications(reload: true, showError: true);
              await provider.markAllAsViewed();
            },
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: provider.notifications.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = provider.notifications[index];
                return _NotificationTile(
                  item: item,
                  dateText: _formatDate(item.createdAt),
                  isUnread: provider.isUnread(item),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final SellerNotificationModel item;
  final String dateText;
  final bool isUnread;

  const _NotificationTile({
    required this.item,
    required this.dateText,
    required this.isUnread,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = item.cleanImageUrl;

    return InkWell(
      onTap: () {
        // Booking / withdraw / account / chat notifications carry a type and
        // data payload: open the screen they refer to.
        final type = item.type?.trim() ?? '';
        if (type.isNotEmpty || (item.data?.isNotEmpty ?? false)) {
          LocalNotificationService.openFromData({
            ...?item.data,
            if (type.isNotEmpty) 'type': type,
            'title': item.title ?? '',
            'body': item.description ?? '',
          });
          return;
        }
        final text =
            '${item.title ?? ''} ${item.description ?? ''}'.toLowerCase();
        if (text.contains('booking') || text.contains('withdraw')) {
          LocalNotificationService.openFromData({
            'title': item.title ?? '',
            'body': item.description ?? '',
          });
          return;
        }
        final userId = item.userId;
        if (userId != null && userId > 0) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChatScreen(
                userId: userId,
                name: item.title ?? '',
              ),
            ),
          );
        } else {
          // Message-style notification without user id → inbox
          final text =
              '${item.title ?? ''} ${item.description ?? ''}'.toLowerCase();
          if (text.contains('message') ||
              text.contains('chat') ||
              text.contains('reply') ||
              text.contains('replied')) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const InboxScreen()),
            );
          }
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isUnread ? const Color(0xFFF6F1FF) : const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isUnread ? const Color(0xFFE0D4F7) : const Color(0xFFEEEEEE),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 52,
              height: 52,
              child: imageUrl != null
                  ? CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => _placeholder(),
                      placeholder: (_, __) => _placeholder(),
                    )
                  : _placeholder(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title?.trim().isNotEmpty == true
                            ? item.title!
                            : (getTranslated('notification', context) ??
                                'Notification'),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight:
                              isUnread ? FontWeight.w700 : FontWeight.w600,
                          color: const Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                    if (isUnread)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(left: 6, top: 4),
                        decoration: const BoxDecoration(
                          color: Color(0xFFE53935),
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                if (item.description?.trim().isNotEmpty == true) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.description!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF616161),
                      height: 1.35,
                    ),
                  ),
                ],
                if (dateText.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    dateText,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF9E9E9E),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFE8E8E8),
      alignment: Alignment.center,
      child: const Icon(
        Icons.notifications_outlined,
        color: Color(0xFF9E9E9E),
        size: 24,
      ),
    );
  }
}
