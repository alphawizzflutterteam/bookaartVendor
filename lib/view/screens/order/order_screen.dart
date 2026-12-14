import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sixvalley_vendor_app/data/model/response/booking_model.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/order_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/globles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/no_data_screen.dart';
import 'package:sixvalley_vendor_app/view/base/paginated_list_view.dart';
import 'package:sixvalley_vendor_app/view/screens/order/widget/booking_list_card_widget.dart';

class OrderScreen extends StatefulWidget {
  final bool isBacButtonExist;
  final bool fromHome;
  const OrderScreen(
      {Key? key, this.isBacButtonExist = false, this.fromHome = false})
      : super(key: key);

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  ScrollController scrollController = ScrollController();
  final searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final order = Provider.of<OrderProvider>(context, listen: false);
      order.getBookingList(
        context,
        1,
        order.orderType,
        order.bookingStartDate != null
            ? formatDate(order.bookingStartDate.toString())
            : '',
        order.endDate != null ? formatDate(order.endDate.toString()) : '',
      );
    });
  }

  Future<void> _refreshBookings(OrderProvider order) async {
    await order.getBookingList(
      context,
      1,
      order.orderType,
      order.bookingStartDate != null
          ? formatDate(order.bookingStartDate.toString())
          : '',
      order.endDate != null ? formatDate(order.endDate.toString()) : '',
      reload: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: CustomAppBar(
          title: getTranslated('bookings', context) ?? 'Bookings',
          isBackButtonExist: widget.isBacButtonExist),
      body: Consumer<OrderProvider>(
        builder: (context, order, child) {
          final List<BookingData>? bookingList = order.bookingModel?.data;

          return Column(
            children: [
              _buildBookingTabBar(),
              Expanded(
                child: RefreshIndicator(
                  color: const Color(0xFF6236B8),
                  onRefresh: () => _refreshBookings(order),
                  child: order.bookingModel == null
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [
                            SizedBox(height: 120),
                            OrderShimmer(),
                          ],
                        )
                      : (bookingList == null || bookingList.isEmpty)
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: const [
                                SizedBox(height: 80),
                                NoDataScreen(title: 'no_order_found'),
                              ],
                            )
                          : SingleChildScrollView(
                              controller: scrollController,
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: PaginatedListView(
                                reverse: false,
                                scrollController: scrollController,
                                enabledPagination: true,
                                totalSize: order.bookingModel?.totalSize,
                                offset: order.bookingModel != null
                                    ? int.parse(
                                        order.bookingModel!.offset.toString())
                                    : null,
                                onPaginate: (int? offset) async {
                                  await order.getBookingList(
                                    context,
                                    offset!,
                                    order.orderType,
                                    order.bookingStartDate != null
                                        ? formatDate(
                                            order.bookingStartDate.toString())
                                        : '',
                                    order.endDate != null
                                        ? formatDate(order.endDate.toString())
                                        : '',
                                    reload: false,
                                  );
                                },
                                itemView: ListView.builder(
                                  itemCount: bookingList.length,
                                  padding: const EdgeInsets.fromLTRB(
                                      20, 4, 20, 16),
                                  physics: const NeverScrollableScrollPhysics(),
                                  shrinkWrap: true,
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                    return BookingListCardWidget(
                                      bookingModel: bookingList[index],
                                    );
                                  },
                                ),
                              ),
                            ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static const Color _tabPurple = Color(0xFF6236B8);

  static const List<_BookingTabConfig> _bookingTabs = [
    _BookingTabConfig(labelKey: 'all', fallback: 'All', index: 0),
    _BookingTabConfig(labelKey: 'pending', fallback: 'Pending', index: 1),
    _BookingTabConfig(labelKey: 'confirmed', fallback: 'Confirmed', index: 7),
    _BookingTabConfig(labelKey: 'completed', fallback: 'Completed', index: 3),
    _BookingTabConfig(labelKey: 'cancelled', fallback: 'Cancelled', index: 6),
  ];

  Widget _buildBookingTabBar() {
    return Consumer<OrderProvider>(
      builder: (context, order, _) {
        return Container(
          color: const Color(0xFFF5F5F5),
          child: Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: _bookingTabs.map((tab) {
                    final label =
                        getTranslated(tab.labelKey, context) ?? tab.fallback;
                    return _bookingTabItem(
                      label: label,
                      index: tab.index,
                      selectedIndex: order.orderTypeIndex,
                    );
                  }).toList(),
                ),
              ),
              const Divider(height: 1, thickness: 1, color: Color(0xFFEEEEEE)),
            ],
          ),
        );
      },
    );
  }

  Widget _bookingTabItem({
    required String label,
    required int index,
    required int selectedIndex,
  }) {
    final isSelected = selectedIndex == index;

    return InkWell(
      onTap: () {
        Provider.of<OrderProvider>(context, listen: false)
            .setIndex(context, index);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? _tabPurple : const Color(0xFF9E9E9E),
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              height: 3,
              width: isSelected ? 42 : 0,
              margin: const EdgeInsets.only(bottom: 2),
              decoration: BoxDecoration(
                color: _tabPurple,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingTabConfig {
  final String labelKey;
  final String fallback;
  final int index;

  const _BookingTabConfig({
    required this.labelKey,
    required this.fallback,
    required this.index,
  });
}

class OrderShimmer extends StatelessWidget {
  const OrderShimmer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 6,
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          decoration: BoxDecoration(
            color: ColorResources.getIconBg(context),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 12, width: 120, color: Colors.white),
                const SizedBox(height: 10),
                Container(height: 10, width: double.infinity, color: Colors.white),
                const SizedBox(height: 8),
                Container(height: 10, width: 180, color: Colors.white),
              ],
            ),
          ),
        );
      },
    );
  }
}
