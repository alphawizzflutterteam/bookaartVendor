import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/helper/network_info.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/notification/my_notification.dart';
import 'package:sixvalley_vendor_app/provider/order_provider.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/manage_Service.dart';
import 'package:sixvalley_vendor_app/view/screens/home/home_page_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/menu/menu_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/order/order_screen.dart';

import '../../base/custom_button.dart';
import '../Subcriptionplans/subscription_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;
  late List<Widget> _screens;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    Provider.of<ProfileProvider>(context, listen: false).getSellerInfo();
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   checkPlanAndShowDialog();
    // });
    _screens = [
      HomePageScreen(callback: () {
        setState(() {
          _setPage(1);
        });
      }),
      const OrderScreen(),
      const ManageServicesScreen(),
      const ProfileMenuScreen(showBackButton: false),
    ];

    NetworkInfo.checkConnectivity(context);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint("onMessage: ${message.data}");
      // Local notification is shown by LocalNotificationService.
      Provider.of<OrderProvider>(context, listen: false)
          .getBookingList(context, 1, 'all', '', '');
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint("onMessageOpenedApp: ${message.data}");
      LocalNotificationService.openFromRemoteMessage(message);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      LocalNotificationService.consumePendingPayload();
    });
  }

  void checkPlanAndShowDialog() async {
    final profileProvider =
        Provider.of<ProfileProvider>(context, listen: false);
    await profileProvider.getSellerInfo();
    final sellerInfo = profileProvider.userInfoModel;
    if (sellerInfo != null) {
      int planStatus = sellerInfo.planStatus ?? 0;
      String endDateString = sellerInfo.endDate ?? '';

      DateTime today = DateTime.now();
      DateTime? endDate;

      try {
        endDate = DateTime.parse(endDateString);
      } catch (e) {
        endDate = null;
      }

      bool shouldShowDialog = false;

      if (planStatus == 0) {
        shouldShowDialog = true;
      } else if (planStatus == 1 &&
          endDate != null &&
          endDate.year == today.year &&
          endDate.month == today.month &&
          endDate.day == today.day) {
        shouldShowDialog = true;
      }

      if (shouldShowDialog) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => _buildCustomDialog(context),
        );
      }
    }
  }

  Widget _buildCustomDialog(BuildContext context) {
    return Dialog(
      backgroundColor: ColorResources.getBottomSheetColor(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 10),
                  Text(
                    "Plan Expired",
                    style: titilliumRegular.copyWith(
                      fontSize: Dimensions.fontSizeLarge,
                      color: Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Dimensions.paddingSizeLarge,
                      13,
                      Dimensions.paddingSizeLarge,
                      0,
                    ),
                    child: Text(
                      "Please purchase a plan to continue using the service.",
                      style: titilliumRegular.copyWith(
                        fontSize: Dimensions.fontSizeLarge,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(
                    height: 80,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        Dimensions.paddingSizeDefault,
                        24,
                        Dimensions.paddingSizeDefault,
                        Dimensions.paddingSizeDefault,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: CustomButton(
                              borderRadius: 15,
                              btnTxt: 'Buy Plan',
                              backgroundColor:
                                  Theme.of(context).colorScheme.error,
                              fontColor: Colors.white,
                              isColor: true,
                              onTap: () {
                                // Add your logout logic or action here
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const SubscriptionScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: Dimensions.paddingSizeSmall),
                          Expanded(
                            child: CustomButton(
                              borderRadius: 15,
                              btnTxt: getTranslated('no', context),
                              isColor: true,
                              fontColor: ColorResources.getTextColor(context),
                              backgroundColor:
                                  Theme.of(context).hintColor.withOpacity(.25),
                              onTap: () => Navigator.pop(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const activeColor = Color(0xFF6236B8);
    const inactiveColor = Color(0xFF9E9E9E);

    return WillPopScope(
      onWillPop: () async {
        if (_pageIndex != 0) {
          _setPage(0);
          return false;
        } else {
          return true;
        }
      },
      child: Scaffold(
        key: _scaffoldKey,
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_outlined,
                    label: getTranslated('home', context) ?? 'Home',
                    index: 0,
                    activeColor: activeColor,
                    inactiveColor: inactiveColor,
                  ),
                  _buildNavItem(
                    icon: Icons.calendar_today_outlined,
                    activeIcon: Icons.calendar_today,
                    label: getTranslated('bookings', context) ?? 'Bookings',
                    index: 1,
                    activeColor: activeColor,
                    inactiveColor: inactiveColor,
                  ),
                  _buildNavItem(
                    icon: Icons.diamond_outlined,
                    activeIcon: Icons.diamond,
                    label: getTranslated('services', context) ?? 'Services',
                    index: 2,
                    activeColor: activeColor,
                    inactiveColor: inactiveColor,
                  ),
                  _buildNavItem(
                    icon: Icons.person_outline,
                    activeIcon: Icons.person,
                    label: getTranslated('profile', context) ?? 'Profile',
                    index: 3,
                    activeColor: activeColor,
                    inactiveColor: inactiveColor,
                  ),
                ],
              ),
            ),
          ),
        ),
        body: PageView.builder(
          controller: _pageController,
          itemCount: _screens.length,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            return _screens[index];
          },
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
    required Color activeColor,
    required Color inactiveColor,
  }) {
    final isActive = _pageIndex == index;
    final color = isActive ? activeColor : inactiveColor;

    return InkWell(
      onTap: () => _setPage(index),
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32,
              height: 3,
              decoration: BoxDecoration(
                color: isActive ? activeColor : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 6),
            Icon(isActive ? activeIcon : icon, color: color, size: 24),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _setPage(int pageIndex) {
    setState(() {
      _pageController.jumpToPage(pageIndex);
      _pageIndex = pageIndex;

      if (_pageIndex == 0) {
        //SchedulerBinding.instance.addPostFrameCallback((_) => checkPlanAndShowDialog());
      }
    });
  }
}
