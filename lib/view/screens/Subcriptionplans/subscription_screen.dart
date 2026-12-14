import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_vendor_app/data/model/response/subscrption_model.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({Key? key}) : super(key: key);

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  static const Color _purple = Color(0xFF6236B8);
  static const Color _orange = Color(0xFFFF8A00);
  static const Color _orangeDark = Color(0xFFE65100);

  final Razorpay _razorpay = Razorpay();

  SubscriptionModel? plansModel;
  bool _isLoading = true;
  bool _isPurchasing = false;
  String? _errorMessage;

  String _selectedPlanId = '';
  int _selectedPlanAmount = 0;
  int? _subscribedPlanId;

  final NumberFormat _currencyFormat = NumberFormat('#,##0', 'en_IN');

  @override
  void initState() {
    super.initState();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    _loadData();
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  Future<String?> _getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.token);
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final profile = Provider.of<ProfileProvider>(context, listen: false);
    await profile.getSellerInfo();
    _subscribedPlanId = _resolveSubscribedPlanId(profile);

    await _fetchPlans();

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  int? _resolveSubscribedPlanId(ProfileProvider profile) {
    final user = profile.userInfoModel;
    if (user == null) return null;
    if ((user.isSubscribed ?? 0) == 1 ||
        (user.subscription ?? 0) > 0 ||
        (user.planStatus ?? 0) == 1) {
      return user.planId;
    }
    return null;
  }

  Future<void> _fetchPlans() async {
    try {
      final token = await _getAuthToken();
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.planListUri}'),
        headers: {
          'Authorization': 'Bearer ${token ?? ''}',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded is Map && decoded['status'] == true) {
          setState(() {
            plansModel = SubscriptionModel.fromJson(
              Map<String, dynamic>.from(decoded),
            );
            _errorMessage = null;
          });
          return;
        }
        setState(() {
          _errorMessage = decoded['message']?.toString() ??
              'Unable to load subscription plans.';
        });
      } else {
        setState(() {
          _errorMessage =
              'Failed to load plans (${response.statusCode}). Please try again.';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Something went wrong. Please check your connection.';
      });
    }
  }

  String _formatPrice(int value) => '₹${_currencyFormat.format(value)}';

  int _finalPrice(SubscriptionList plan) =>
      calculateFinalPrice(plan.amount ?? 0, _resolvedDiscount(plan));

  /// Amount saved on a plan. The admin "Plan Discount Amount" is the final
  /// (discounted) price, matching the backend's Plan::getPayableAmount(), so
  /// the saving is amount − discount price. No valid discount price → 0.
  int _resolvedDiscount(SubscriptionList plan) {
    final amount = plan.amount ?? 0;
    final discountPrice = plan.discountAmount ?? 0;
    if (discountPrice <= 0 || discountPrice >= amount) return 0;
    return amount - discountPrice;
  }

  bool _isSubscribedPlan(SubscriptionList plan) =>
      _subscribedPlanId != null && _subscribedPlanId == plan.id;

  List<String> _parseBenefits(String? html) {
    if (html == null || html.isEmpty) return [];

    String clean(String raw) {
      final withoutTags = raw.replaceAll(RegExp(r'<[^>]*>'), '');
      return _decodeHtmlEntities(withoutTags).trim();
    }

    final liRegex = RegExp(r'<li[^>]*>(.*?)</li>', dotAll: true);
    final matches = liRegex.allMatches(html);
    if (matches.isNotEmpty) {
      return matches
          .map((m) => clean(m.group(1) ?? ''))
          .where((s) => s.isNotEmpty)
          .toList();
    }
    // Split on line breaks and closing block tags first, then clean each line,
    // so paragraphs stay as separate points instead of one joined line.
    final text = html
        .replaceAll(
            RegExp(r'<br\s*/?>|</(p|div|h[1-6])\s*>', caseSensitive: false),
            '\n')
        .replaceAll(RegExp(r'<[^>]*>'), '');
    return text
        .split('\n')
        .map((s) => _decodeHtmlEntities(s))
        .where((s) => s.isNotEmpty)
        .toList();
  }

  String _decodeHtmlEntities(String input) {
    return input
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'")
        .replaceAllMapped(RegExp(r'&#(\d+);'), (match) {
          final code = int.tryParse(match.group(1) ?? '');
          return code == null ? match.group(0)! : String.fromCharCode(code);
        })
        .replaceAllMapped(RegExp(r'&#x([0-9a-fA-F]+);'), (match) {
          final code = int.tryParse(match.group(1) ?? '', radix: 16);
          return code == null ? match.group(0)! : String.fromCharCode(code);
        })
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF1A1A1A), size: 20),
        ),
        title: Text(
          getTranslated('Subscription_Plans', context) ?? 'Subscription',
          style: const TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _purple))
          : RefreshIndicator(
              onRefresh: _loadData,
              color: _purple,
              child: _buildBody(),
            ),
    );
  }

  Widget _buildBody() {
    if (_errorMessage != null && (plansModel?.data?.isEmpty ?? true)) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          _emptyState(
            icon: Icons.error_outline,
            message: _errorMessage!,
            actionLabel: 'Retry',
            onAction: _loadData,
          ),
        ],
      );
    }

    final plans = plansModel?.data ?? [];
    if (plans.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          _emptyState(
            icon: Icons.card_membership_outlined,
            message: 'No subscription plans available right now.',
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 24),
      children: [
        if (_subscribedPlanId != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _buildActivePlanBanner(plans),
          ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Choose a Plan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A1A),
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Subscribe to unlock all vendor features and start receiving bookings.',
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF757575),
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: _planCarouselHeight(plans),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: plans.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final screenWidth = MediaQuery.of(context).size.width;
              return SizedBox(
                width: screenWidth * 0.82,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: _buildPlanCard(plans[index]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  double _planCarouselHeight(List<SubscriptionList> plans) {
    double maxHeight = 0;
    for (final plan in plans) {
      final benefits = _parseBenefits(plan.description);
      final benefitCount = benefits.isEmpty ? 0 : benefits.take(3).length;
      final isActive = _isSubscribedPlan(plan);
      // header + paddings + title/price block + benefits + button
      final height = (isActive ? 36.0 : 0.0) +
          (_planImageUrl(plan) != null ? _planImageHeight : 0.0) +
          32.0 +
          120.0 +
          (benefitCount > 0 ? 30.0 + (benefitCount * 30.0) : 0.0) +
          64.0;
      if (height > maxHeight) maxHeight = height;
    }
    return maxHeight.clamp(320.0, 480.0 + _planImageHeight);
  }

  static const double _planImageHeight = 140.0;

  /// Full image URL for a plan, or null when the plan has no usable image.
  String? _planImageUrl(SubscriptionList plan) {
    final image = plan.image?.trim() ?? '';
    if (image.isEmpty || image.endsWith('/def.png')) return null;
    if (image.startsWith('http')) return image;
    return '${AppConstants.baseUrl}/storage/app/public/plan/$image';
  }

  Widget _buildPlanImage(SubscriptionList plan, {required bool roundTop}) {
    final url = _planImageUrl(plan);
    if (url == null) return const SizedBox.shrink();
    return ClipRRect(
      borderRadius: roundTop
          ? const BorderRadius.only(
              topLeft: Radius.circular(15),
              topRight: Radius.circular(15),
            )
          : BorderRadius.zero,
      child: CachedNetworkImage(
        imageUrl: url,
        height: _planImageHeight,
        width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(
          height: _planImageHeight,
          color: const Color(0xFFF3F3F3),
        ),
        errorWidget: (_, __, ___) => Container(
          height: _planImageHeight,
          color: const Color(0xFFF3F3F3),
          child: const Icon(Icons.card_membership_outlined,
              size: 40, color: Color(0xFFBDBDBD)),
        ),
      ),
    );
  }

  Widget _buildActivePlanBanner(List<SubscriptionList> plans) {
    SubscriptionList? activePlan;
    for (final plan in plans) {
      if (plan.id == _subscribedPlanId) {
        activePlan = plan;
        break;
      }
    }

    final profile = Provider.of<ProfileProvider>(context, listen: false);
    final user = profile.userInfoModel;
    final title = activePlan?.title ?? 'Active Plan';
    final endDate = user?.endDate;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 22),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF9800), Color(0xFFE65100)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: _orange.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: 4,
            top: 0,
            bottom: 0,
            child: Center(
              child: Icon(
                Icons.verified,
                size: 96,
                color: Colors.white.withValues(alpha: 0.18),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle_outline,
                        color: Colors.white, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      getTranslated('active_plan', context) ?? 'Active Plan',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              if (activePlan != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined,
                        size: 14, color: Colors.white.withValues(alpha: 0.9)),
                    const SizedBox(width: 6),
                    Text(
                      '${activePlan.days ?? 0} days validity • ${_formatPrice(_finalPrice(activePlan))}',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.95),
                      ),
                    ),
                  ],
                ),
              ],
              if (endDate != null && endDate.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.event,
                          size: 14, color: Colors.white.withValues(alpha: 0.9)),
                      const SizedBox(width: 6),
                      Text(
                        'Valid till: $endDate',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.95),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard(SubscriptionList plan) {
    final isSubscribed = _isSubscribedPlan(plan);
    final finalPrice = _finalPrice(plan);
    final discountPercent =
        calculateDiscount(plan.amount ?? 0, _resolvedDiscount(plan));
    final benefits = _parseBenefits(plan.description);
    final accentColor = isSubscribed ? _purple : _orange;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSubscribed ? _purple : const Color(0xFFE0E0E0),
          width: isSubscribed ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isSubscribed)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: const BoxDecoration(
                color: _purple,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(15),
                  topRight: Radius.circular(15),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.verified, color: Colors.white, size: 15),
                  const SizedBox(width: 6),
                  Text(
                    getTranslated('current_active_plan', context) ??
                        'CURRENT ACTIVE PLAN',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
          _buildPlanImage(plan, roundTop: !isSubscribed),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        plan.title ?? '',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                    if (plan.sellerType?.isNotEmpty == true)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F3F3),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          plan.sellerType!.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF757575),
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${plan.days ?? 0} Days Validity',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF9E9E9E),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Text(
                      _formatPrice(finalPrice),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    if (_resolvedDiscount(plan) > 0) ...[
                      Text(
                        _formatPrice(plan.amount ?? 0),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF9E9E9E),
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEBEE),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Save $discountPercent%',
                          style: const TextStyle(
                            color: Color(0xFFE53935),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (benefits.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    getTranslated('plan_details', context) ?? 'PLAN DETAILS',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF9E9E9E),
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...benefits.take(3).map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildBenefitCheck(accentColor),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  item,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF4A4A4A),
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: isSubscribed
                      ? ElevatedButton(
                          onPressed: null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEAEAEA),
                            disabledBackgroundColor: const Color(0xFFEAEAEA),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            getTranslated('current_plan', context) ??
                                'Current Plan',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF757575),
                            ),
                          ),
                        )
                      : ElevatedButton(
                          onPressed: _isPurchasing
                              ? null
                              : () => _confirmSubscribe(plan),
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: accentColor,
                            disabledBackgroundColor:
                                accentColor.withValues(alpha: 0.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isPurchasing
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  getTranslated('subscribe_now', context) ??
                                      'Subscribe Now',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitCheck(Color color) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.check,
        size: 12,
        color: Colors.white,
      ),
    );
  }

  Widget _emptyState({
    required IconData icon,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icon, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: robotoRegular.copyWith(
              fontSize: 14,
              color: const Color(0xFF757575),
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            ElevatedButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ],
      ),
    );
  }

  void _confirmSubscribe(SubscriptionList plan) {
    final finalPrice = _finalPrice(plan);
    if (finalPrice <= 0) {
      showCustomSnackBar('Plan amount is not valid.', context);
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Subscribe to ${plan.title}', style: robotoMedium),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You will be charged ${_formatPrice(finalPrice)} via Razorpay.',
              style: robotoRegular.copyWith(fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              'Validity: ${plan.days ?? 0} days',
              style: robotoRegular.copyWith(
                fontSize: 13,
                color: const Color(0xFF757575),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _selectedPlanId = plan.id.toString();
              _selectedPlanAmount = finalPrice;
              _openRazorpayCheckout(finalPrice, plan.title ?? 'Plan');
            },
            child: const Text('Pay Now'),
          ),
        ],
      ),
    );
  }

  void _openRazorpayCheckout(int amount, String planTitle) {
    final options = {
      'key': AppConstants.razorpayKey,
      'amount': amount * 100,
      'currency': 'INR',
      'name': AppConstants.appName,
      'description': planTitle,
      'image': 'assets/image/logo_image.png',
    };
    _razorpay.open(options);
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    if (_selectedPlanId.isEmpty) return;
    await _subscribePlan(
      planId: _selectedPlanId,
      transactionId: response.paymentId ?? '',
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    showCustomSnackBar(
      response.message ?? 'Payment failed. Please try again.',
      context,
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {}

  Future<void> _subscribePlan({
    required String planId,
    required String transactionId,
  }) async {
    setState(() => _isPurchasing = true);

    try {
      final token = await _getAuthToken();
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.planSubscribeUri}'),
        headers: {
          'Authorization': 'Bearer ${token ?? ''}',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'plan_id': int.tryParse(planId) ?? planId,
          'transaction_id': transactionId,
          'remark': 'Razorpay payment',
        }),
      );

      final decoded = json.decode(response.body);
      final message = decoded is Map
          ? (decoded['message']?.toString() ??
              decoded['msg']?.toString() ??
              'Subscription updated.')
          : 'Subscription updated.';
      final isSuccess = decoded is Map &&
          (decoded['status'] == true ||
              decoded['status'] == 1 ||
              decoded['response_code'] == '1');

      if (response.statusCode == 200 && isSuccess) {
        if (mounted) {
          showCustomSnackBar(message, context, isError: false, isToaster: true);
        }
        final profile =
            Provider.of<ProfileProvider>(context, listen: false);
        await profile.getSellerInfo();
        if (mounted) {
          setState(() {
            _subscribedPlanId = _resolveSubscribedPlanId(profile);
          });
          await _fetchPlans();
        }
      } else {
        if (mounted) {
          showCustomSnackBar(message, context);
        }
      }
    } catch (e) {
      if (mounted) {
        showCustomSnackBar(
          'Failed to complete subscription. Please contact support.',
          context,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPurchasing = false);
      }
    }
  }

  int calculateDiscount(int amount, int discountAmount) {
    if (amount > 0 && discountAmount > 0) {
      return ((discountAmount / amount) * 100).round();
    }
    return 0;
  }

  int calculateFinalPrice(int amount, int discountAmount) {
    if (discountAmount <= 0) return amount;
    final price = amount - discountAmount;
    return price > 0 ? price : 0;
  }
}
