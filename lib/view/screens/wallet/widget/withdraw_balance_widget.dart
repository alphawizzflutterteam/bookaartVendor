import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/helper/price_converter.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/view/base/custom_edit_dialog.dart';

class WithdrawBalanceWidget extends StatefulWidget {
  const WithdrawBalanceWidget({Key? key}) : super(key: key);

  @override
  State<WithdrawBalanceWidget> createState() => _WithdrawBalanceWidgetState();
}

class _WithdrawBalanceWidgetState extends State<WithdrawBalanceWidget> {
  static const Color _purple = Color(0xFF6236B8);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProfileProvider>(context, listen: false).getSellerInfo();
    });
  }

  void _onWithdraw(ProfileProvider seller) {
    final wallet = seller.userInfoModel?.wallet;
    final balance = wallet?.totalEarning ?? 0.0;
    final maintain = double.tryParse(
          seller.userInfoModel?.wallet_maintain?.toString() ?? '500',
        ) ??
        500;

    if (wallet == null) {
      Fluttertoast.showToast(gravity: ToastGravity.TOP,
        msg: 'Wallet balance not available. Please try again.',
      );
      return;
    }
    if (balance <= maintain) {
      Fluttertoast.showToast(gravity: ToastGravity.TOP,
        msg:
            'Please maintain amount greater than ₹${maintain.toStringAsFixed(0)}',
      );
      return;
    }

    showModalBottomSheet(
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      context: context,
      builder: (_) => const CustomEditDialog(type: 2),
    ).then((_) => seller.getSellerInfo());
  }

  Widget _miniStat(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(builder: (context, seller, _) {
      final balance = seller.userInfoModel?.wallet?.totalEarning ?? 0.0;
      final pending = seller.userInfoModel?.wallet?.pendingWithdraw ?? 0.0;
      final withdrawn = seller.userInfoModel?.wallet?.withdrawn ?? 0.0;

      return Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [_purple, Color(0xFF8B5CF6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: _purple.withOpacity(0.28),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        getTranslated('available_balance', context) ??
                            'Available Balance',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        PriceConverter.convertPrice(context, balance),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Track money already requested / paid out.
            Row(
              children: [
                Expanded(
                  child: _miniStat(
                    getTranslated('pending_withdraw', context) ??
                        'Pending Withdraw',
                    PriceConverter.convertPrice(context, pending),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _miniStat(
                    getTranslated('withdrawn', context) ?? 'Withdrawn',
                    PriceConverter.convertPrice(context, withdrawn),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => _onWithdraw(seller),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: _purple,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  getTranslated('withdraw', context) ?? 'Withdraw',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _purple,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
