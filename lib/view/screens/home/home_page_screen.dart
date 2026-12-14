import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/booking_model.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/bank_info_provider.dart';
import 'package:sixvalley_vendor_app/provider/chat_provider.dart';
import 'package:sixvalley_vendor_app/provider/delivery_man_provider.dart';
import 'package:sixvalley_vendor_app/provider/localization_provider.dart';
import 'package:sixvalley_vendor_app/provider/notification_provider.dart';
import 'package:sixvalley_vendor_app/provider/order_provider.dart';
import 'package:sixvalley_vendor_app/provider/product_provider.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/provider/shipping_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/view/base/custom_loader.dart';
import 'package:sixvalley_vendor_app/view/screens/Subcriptionplans/subscription_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/home/widget/home_dashboard_widgets.dart';
import 'package:sixvalley_vendor_app/view/screens/home/widget/new_booking_card_widget.dart';
import 'package:sixvalley_vendor_app/view/screens/profile/profile_screen.dart';

class HomePageScreen extends StatefulWidget {
  final Function? callback;
  const HomePageScreen({
    Key? key,
    this.callback,
  }) : super(key: key);

  @override
  State<HomePageScreen> createState() => _HomePageScreenState();
}

class _HomePageScreenState extends State<HomePageScreen> {
  final ScrollController _scrollController = ScrollController();

  Future<void> _loadData(BuildContext context, bool reload) async {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final languageCode =
        Provider.of<LocalizationProvider>(context, listen: false)
            .locale
            .languageCode;

    await Future.wait([
      Provider.of<ProfileProvider>(context, listen: false).getSellerInfo(),
      Provider.of<BankInfoProvider>(context, listen: false)
          .getBankInfo(context),
      orderProvider.getHomePendingBookings(reload: reload),
      orderProvider.getServiceStatistics(),
      Provider.of<ChatProvider>(context, listen: false).getUnreadCount(),
      Provider.of<ChatProvider>(context, listen: false)
          .getConversations(context, 1, silent: true),
      Provider.of<NotificationProvider>(context, listen: false)
          .getNotifications(),
    ]);

    // Analytics / revenue after primary data — reduces burst rate-limits (429).
    await Future.wait([
      orderProvider.getAnalyticsFilterData(context, 'overall'),
      Provider.of<BankInfoProvider>(context, listen: false)
          .getDashboardRevenueData(context, 'yearEarn'),
    ]);

    // Secondary lists — fire and forget so refresh feels snappy
    Provider.of<SplashProvider>(context, listen: false).getColorList();
    Provider.of<ProductProvider>(context, listen: false)
        .getStockOutProductList(1, languageCode);
    Provider.of<ProductProvider>(context, listen: false)
        .getMostPopularProductList(1, context, languageCode);
    Provider.of<ProductProvider>(context, listen: false)
        .getTopSellingProductList(1, context, languageCode);
    Provider.of<ShippingProvider>(context, listen: false)
        .getCategoryWiseShippingMethod();
    Provider.of<ShippingProvider>(context, listen: false)
        .getSelectedShippingMethodType(context);
    Provider.of<DeliveryManProvider>(context, listen: false)
        .getTopDeliveryManList(context);
  }

  @override
  void initState() {
    super.initState();
    _loadData(context, false);
    Provider.of<OrderProvider>(context, listen: false)
        .setAnalyticsFilterName(context, 'overall', false);
    Provider.of<OrderProvider>(context, listen: false)
        .setAnalyticsFilterType(0, false);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final profileProvider =
          Provider.of<ProfileProvider>(context, listen: false);
      // seller-info already requested in _loadData — reuse in-flight call.
      await profileProvider.getSellerInfo();
      if (!mounted) return;
      // Already subscribed → never show subscribe dialog
      if (profileProvider.isSubscribed) return;
      showSubscribeDialog(context);
    });
  }

  void showSubscribeDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(
            children: [
              Container(
                height: 400,
                width: 300,
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                      child: Image.asset(
                        'assets/image/subscribed.png',
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          Text(
                            getTranslated('subscribe_now', context) ??
                                'Subscribe Now',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            getTranslated('subscribe_message', context) ??
                                'Unlock all features and enjoy the full experience by purchasing a plan',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => SubscriptionScreen(),
                                  ),
                                );
                              },
                              child: Text(
                                getTranslated('subscribe_app_now', context) ??
                                    'Subscribe the App Now',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  child: const CircleAvatar(
                    radius: 14,
                    backgroundColor: Colors.black87,
                    child: Icon(
                      Icons.close,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        body: Consumer<OrderProvider>(
          builder: (context, order, child) {
            final List<BookingData>? bookingList = order.homeBookingModel?.data;
            final bool isInitialLoading = order.homeBookingModel == null;

            return RefreshIndicator(
              color: const Color(0xFF6236B8),
              onRefresh: () async {
                Provider.of<OrderProvider>(context, listen: false)
                    .setAnalyticsFilterName(context, 'overall', true);
                Provider.of<OrderProvider>(context, listen: false)
                    .setAnalyticsFilterType(0, true);
                // Keep existing list visible while refreshing
                await _loadData(context, false);
              },
              child: isInitialLoading
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 240),
                        CustomLoader(),
                      ],
                    )
                  : CustomScrollView(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        const SliverToBoxAdapter(
                          child: HomeHeaderWidget(),
                        ),
                        SliverToBoxAdapter(
                          child: Consumer<ProfileProvider>(
                            builder: (context, profile, _) {
                              final user = profile.userInfoModel;
                              if (user == null ||
                                  user.hasAvailabilityTimeSlot) {
                                return const SizedBox.shrink();
                              }
                              return _TimeSlotReminderBanner(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const ProfileScreen(),
                                    ),
                                  ).then((_) {
                                    if (!mounted) return;
                                    Provider.of<ProfileProvider>(context,
                                            listen: false)
                                        .getSellerInfo();
                                  });
                                },
                              );
                            },
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: HomeStatsGridWidget(
                            onOpenBookings: widget.callback,
                          ),
                        ),
                        const SliverToBoxAdapter(
                          child: SizedBox(height: 16),
                        ),
                        const SliverToBoxAdapter(
                          child: HomeReferEarnBanner(),
                        ),
                        const SliverToBoxAdapter(
                          child: SizedBox(height: 4),
                        ),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              getTranslated('new_bookings', context) ??
                                  'New Bookings',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[800],
                              ),
                            ),
                          ),
                        ),
                        const SliverToBoxAdapter(
                          child: SizedBox(height: 12),
                        ),
                        if (bookingList == null || bookingList.isEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 32),
                              child: Center(
                                child: Text(
                                  getTranslated('no_new_bookings', context) ??
                                      'No new bookings',
                                  style: TextStyle(
                                    color: Colors.grey[500],
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  return NewBookingCardWidget(
                                    bookingModel: bookingList[index],
                                  );
                                },
                                childCount: bookingList.length,
                              ),
                            ),
                          ),
                        const SliverToBoxAdapter(
                          child: SizedBox(height: 24),
                        ),
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }
}

class _TimeSlotReminderBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _TimeSlotReminderBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4E5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFFE0B2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  color: Color(0xFFE67E22),
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    getTranslated('add_at_least_one_time_slot', context) ??
                        'At least one time slot you have to be added for the bookings',
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF8A5A00),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFFE67E22),
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
