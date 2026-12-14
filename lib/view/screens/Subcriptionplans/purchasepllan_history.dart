import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_vendor_app/data/model/response/plan_history_model.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';

import 'app_token_data.dart';

class PlanHistoryPage extends StatefulWidget {
  const PlanHistoryPage({Key? key}) : super(key: key);

  @override
  State<PlanHistoryPage> createState() => _PlanHistoryPageState();
}

class _PlanHistoryPageState extends State<PlanHistoryPage>
    with SingleTickerProviderStateMixin {
  static const Color _purple = Color(0xFF6236B8);
  static const Color _orange = Color(0xFFFF8A00);
  static const Color _orangeDark = Color(0xFFB74F00);

  PlanhistoryModel? planHistoryModel;
  bool isLoading = true;
  late TabController _tabController;

  @override
  void initState() {
    // TODO: implement initState
    getPlanHistory();
    _tabController = TabController(length: 2, vsync: this);

    super.initState();
  }

  String formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  int getDaysRemaining(String expireDateStr) {
    try {
      final expireDate = DateTime.parse(expireDateStr);
      final now = DateTime.now();
      return expireDate.difference(now).inDays;
    } catch (e) {
      return 0;
    }
  }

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
        });
  }

  int _resolveDiscountAmount(Plan? plan) {
    // "Plan Discount Amount" is the final (discounted) price, so the saving is
    // amount − discount price.
    final amount = plan?.amount ?? 0;
    final discountPrice = plan?.discountAmount ?? 0;
    if (discountPrice > 0 && discountPrice < amount) {
      return amount - discountPrice;
    }

    final histories = planHistoryModel?.data?.planHistory ?? [];
    if (histories.isNotEmpty && amount > 0) {
      final paid =
          double.tryParse(histories.first.amount?.toString() ?? '')?.round() ??
              0;
      if (paid > 0 && paid < amount) {
        return amount - paid;
      }
    }
    return 0;
  }

  String _formatHistoryDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('MMM dd, yyyy • hh:mm a').format(date);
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
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A1A)),
        ),
        title: Text(
          getTranslated('subscriptions', context) ?? 'Subscriptions',
          style: const TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: _purple))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F0FA),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicator: BoxDecoration(
                        color: _purple,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      labelColor: Colors.white,
                      unselectedLabelColor: const Color(0xFF757575),
                      labelStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      tabs: [
                        Tab(
                          text: getTranslated('active_plan', context) ??
                              'Active Plan',
                        ),
                        Tab(
                          text: getTranslated('history', context) ?? 'History',
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    color: _purple,
                    // Tab pages sit under the horizontal TabBarView (depth 1).
                    notificationPredicate: (notification) =>
                        notification.depth == 1,
                    onRefresh: () async {
                      await getPlanHistory();
                    },
                    child: TabBarView(
                    controller: _tabController,
                    children: [
                      planHistoryModel?.data != null
                          ? _buildActivePlanTab()
                          : _scrollableEmpty(Center(
                              child: Text(
                                getTranslated('no_active_plan', context) ??
                                    'No active plan',
                              ),
                            )),
                      planHistoryModel?.data?.planHistory != null
                          ? _buildHistoryTab()
                          : _scrollableEmpty(Center(
                              child: Text(
                                getTranslated('no_history_found', context) ??
                                    'No history',
                              ),
                            )),
                    ],
                  ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget listTile(PlanHistory planHistory) {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text("Title : ${planHistory.plan!.title}"),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // SizedBox(
                    //   height: 5.0,
                    // ),
                    // Text(
                    //     "Description : ${planHistory.plan!.description}"),
                    SizedBox(
                      height: 5.0,
                    ),
                    Text(
                        "Expiry Date: ${planHistory.expireDate.toString().split(" ")[0]}"),
                    SizedBox(
                      height: 5.0,
                    ),
                    Text("â‚¹ ${planHistory.plan!.amount}"),
                  ],
                ),
              ),
              // Wrap(
              //   children: [
              //     Chip(
              //         backgroundColor: AppColor().colorPrimary(),
              //         label: Text(
              //           "Purchase Date: ${planHistory.plan!.createdAt.toString().split(" ")[0]}",
              //           style: TextStyle(color: Colors.white),
              //         )),
              //   ],
              // )
            ],
          ),
        ),
      ),
    );
  }

  /// Lets empty states be pulled to refresh.
  Widget _scrollableEmpty(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(height: constraints.maxHeight, child: child),
      ),
    );
  }

  getPlanHistory() async {
    try {
      var userId = await MyToken.getUserID();

      var request = http.MultipartRequest('POST',
          Uri.parse('${AppConstants.baseUrl}/api/v1/auth/my_plan'));
      request.fields.addAll({'user_id': userId});

      http.StreamedResponse response = await request.send();
      print("sfsfsfs${request}");

      if (response.statusCode == 200) {
        final str = await response.stream.bytesToString();
        print(str);
        var finalResponse = PlanhistoryModel.fromJson(json.decode(str));
        setState(() {
          planHistoryModel = finalResponse;
        });
        log(finalResponse.toString());
        //return PlansModel.fromJson(json.decode(str));
      } else {
        return null;
      }
      setState(() {
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print(e);
    }
  }

  Widget _buildActivePlanTab() {
    final activePlan = planHistoryModel?.data?.activePlan;
    final originalPrice = activePlan?.amount ?? 0;
    final discountAmount = _resolveDiscountAmount(activePlan);
    final finalPrice = (originalPrice - discountAmount).clamp(0, originalPrice);

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Active Plan Card
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_orange, _orangeDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: _orange.withValues(alpha: 0.35),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Background pattern
                Positioned(
                  right: -20,
                  top: -20,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.1),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.workspace_premium,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  planHistoryModel?.data?.activePlan?.title ?? '',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'ACTIVE',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: _buildInfoItem(
                              icon: Icons.calendar_today,
                              label: 'Start Date',
                              value: formatDate(planHistoryModel?.data?.purchaseDate.toString() ?? ''),
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 40,
                            color: Colors.white.withOpacity(0.3),
                          ),
                          Expanded(
                            child: _buildInfoItem(
                              icon: Icons.event,
                              label: 'Expire Date',
                              value: formatDate(planHistoryModel?.data?.expireDate.toString() ?? ''),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Plan Details
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Plan Details',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                _buildDetailRow('Original Price', '₹$originalPrice'),
                _buildDetailRow('Discount', '- ₹$discountAmount',
                    isDiscount: true),
                const Divider(height: 24),
                _buildDetailRow('Final Price', '₹$finalPrice',
                    isBold: true, isFinal: true),
                const SizedBox(height: 16),
               /* Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.amber.shade50, Colors.orange.shade50],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.verified, color: Colors.amber.shade700, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Minimum Business Guarantee',
                              style: TextStyle(
                                color: Colors.amber.shade900,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'â‚¹50,000 business return in 1 year',
                              style: TextStyle(
                                color: Colors.amber.shade800,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),*/
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Benefits
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Plan Benefits',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                ..._parseBenefits(activePlan?.description).map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF0E8),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check,
                            size: 16,
                            color: _orange,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF4A4A4A),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildHistoryTab() {
    return planHistoryModel?.data?.planHistory?.isEmpty ?? true
        ? _scrollableEmpty(Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            getTranslated('no_history_found', context) ?? 'No History Found',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ))
        : ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      itemCount: planHistoryModel?.data?.planHistory?.length ?? 0,
      itemBuilder: (context, index) {
        final history = planHistoryModel?.data?.planHistory?[index];
        return _buildHistoryCard(history);
      },
    );
  }

  Widget _buildHistoryCard(PlanHistory? history) {
    final isSuccess = history?.status?.toLowerCase() == 'success';
    final txnId = history?.transactionId ?? '';
    final paymentLabel =
        (history?.remark ?? '').toLowerCase().contains('razorpay')
            ? 'Razorpay'
            : (history?.remark?.isNotEmpty == true
                ? history!.remark!
                : 'Razorpay');

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0E8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.bolt, color: _orange, size: 24),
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
                            history?.plan?.title ?? '',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                        ),
                        if (isSuccess)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'SUCCESS',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF2E7D32),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _formatHistoryDate(history?.createdAt),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF9E9E9E),
                      ),
                    ),
                    if (txnId.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'ID: #$txnId',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF9E9E9E),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                '\u20B9${history?.amount ?? '0'}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const Spacer(),
              const Icon(Icons.account_balance_wallet_outlined,
                  size: 16, color: Color(0xFF9E9E9E)),
              const SizedBox(width: 4),
              Text(
                paymentLabel,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF9E9E9E),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({required IconData icon, required String label, required String value}) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value,
      {bool isDiscount = false, bool isBold = false, bool isFinal = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isFinal ? 15 : 14,
              color: isFinal ? const Color(0xFF1A1A1A) : const Color(0xFF757575),
              fontWeight: isBold ? FontWeight.w700 : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isFinal ? 20 : 14,
              color: isDiscount
                  ? const Color(0xFFE53935)
                  : (isFinal
                      ? const Color(0xFF6D4C41)
                      : const Color(0xFF424242)),
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
