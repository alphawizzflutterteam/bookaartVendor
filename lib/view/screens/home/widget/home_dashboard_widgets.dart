import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/booking_model.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/order_provider.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/provider/chat_provider.dart';
import 'package:sixvalley_vendor_app/provider/notification_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/view/screens/chat/inbox_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/menu/menu_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/notification/notification_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/order/order_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/profile/referral_code_screen.dart';

class HomeHeaderWidget extends StatelessWidget {
  const HomeHeaderWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer3<ProfileProvider, ChatProvider, NotificationProvider>(
      builder: (context, profile, chat, notification, _) {
        final seller = profile.userInfoModel;
        final name = '${seller?.fName ?? ''} ${seller?.lName ?? ''}'.trim();
        final imageUrl = seller?.image != null && seller!.image!.isNotEmpty
            ? '${Provider.of<SplashProvider>(context, listen: false).baseUrls!.sellerImageUrl}/${seller.image}'
            : null;

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 42, 20, 8),
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ProfileMenuScreen(),
                    ),
                  );
                },
                child: CircleAvatar(
                  radius: 26,
                  backgroundColor: const Color(0xFFE8E8E8),
                  backgroundImage: imageUrl != null
                      ? CachedNetworkImageProvider(imageUrl)
                      : null,
                  child: imageUrl == null
                      ? const Icon(Icons.person, color: Color(0xFF9E9E9E))
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isNotEmpty
                          ? name
                          : (getTranslated('vendor', context) ?? 'Vendor'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      getTranslated('hello_greeting', context) ?? 'Hello! 👋',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF9E9E9E),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotificationScreen(),
                    ),
                  ).then((_) {
                    if (!context.mounted) return;
                    Provider.of<NotificationProvider>(context, listen: false)
                        .getNotifications();
                  });
                },
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(
                      Icons.notifications_outlined,
                      color: Color(0xFF1A1A1A),
                      size: 26,
                    ),
                    if (notification.hasUnread)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE53935),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const InboxScreen()),
                  ).then((_) {
                    if (!context.mounted) return;
                    Provider.of<ChatProvider>(context, listen: false)
                        .getUnreadCount();
                  });
                },
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(
                      Icons.chat_bubble_outline,
                      color: Color(0xFF1A1A1A),
                      size: 26,
                    ),
                    if (chat.hasUnreadMessages)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE53935),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class HomeStatsGridWidget extends StatelessWidget {
  /// Switches the dashboard to the Bookings tab. When null, the bookings
  /// list is pushed as a new screen instead.
  final Function? onOpenBookings;
  const HomeStatsGridWidget({Key? key, this.onOpenBookings}) : super(key: key);

  /// Opens the bookings list filtered by [tabIndex] (same indexes as the
  /// Bookings screen tabs: 0 all, 1 pending, 7 confirmed, 3 completed).
  void _openBookings(BuildContext context, int tabIndex) {
    Provider.of<OrderProvider>(context, listen: false)
        .setIndex(context, tabIndex);
    if (onOpenBookings != null) {
      onOpenBookings!();
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const OrderScreen(isBacButtonExist: true),
        ),
      );
    }
  }

  int _totalBookings(Counts? counts) {
    if (counts == null) return 0;
    return (counts.pending ?? 0) +
        (counts.confirmed ?? 0) +
        (counts.completed ?? 0) +
        (counts.cancelled ?? 0) +
        (counts.rescheduled ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, order, _) {
        // Prefer the dedicated service-statistics API; fall back to booking
        // list counts / analytics when it hasn't loaded yet.
        final counts = order.serviceStatistics ?? order.bookingModel?.counts;
        final analytics = order.businessAnalyticsFilterData;

        final pending = counts?.pending ?? analytics?.pending ?? 0;
        final confirmed = counts?.confirmed ?? analytics?.confirmed ?? 0;
        final completed = counts?.completed ?? analytics?.complete ?? 0;

        final stats = <Map<String, dynamic>>[
          {
            'label':
                getTranslated('total_bookings', context) ?? 'TOTAL BOOKINGS',
            'value': counts != null
                ? _totalBookings(counts)
                : pending + confirmed + completed,
            'tab': 0,
          },
          {
            'label':
                (getTranslated('pending', context) ?? 'PENDING').toUpperCase(),
            'value': pending,
            'tab': 1,
          },
          {
            'label': (getTranslated('confirmed', context) ?? 'CONFIRMED')
                .toUpperCase(),
            'value': confirmed,
            'tab': 7,
          },
          {
            'label': (getTranslated('completed', context) ?? 'COMPLETED')
                .toUpperCase(),
            'value': completed,
            'tab': 3,
          },
        ];

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 108,
            ),
            itemCount: stats.length,
            itemBuilder: (context, index) {
              return _StatCard(
                label: stats[index]['label'] as String,
                value: stats[index]['value'] as int,
                onTap: () =>
                    _openBookings(context, stats[index]['tab'] as int),
              );
            },
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final VoidCallback? onTap;

  const _StatCard({required this.label, required this.value, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0E8),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              color: Color(0xFFC87941),
              size: 18,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF9E9E9E),
                  letterSpacing: 0.2,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value.toString(),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1B5E5E),
                  height: 1.1,
                ),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }
}

class HomeReferEarnBanner extends StatelessWidget {
  const HomeReferEarnBanner({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ReferralCodeScreen()),
            );
          },
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6236B8), Color(0xFF8E54E9)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6236B8).withOpacity(0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.card_giftcard_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        getTranslated('refer_and_earn', context) ??
                            'Refer & Earn',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        getTranslated('refer_and_earn_subtitle', context) ??
                            'Invite others and earn rewards',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
