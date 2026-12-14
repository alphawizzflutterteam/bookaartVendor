import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/transaction_model.dart';
import 'package:sixvalley_vendor_app/helper/date_converter.dart';
import 'package:sixvalley_vendor_app/helper/price_converter.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/provider/transaction_provider.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/no_data_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/wallet/widget/withdraw_balance_widget.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({Key? key}) : super(key: key);

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  static const Color _purple = Color(0xFF6236B8);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<TransactionProvider>(context, listen: false);
      provider.getTransactionList(context, 'all', '', '');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F9),
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBar(title: getTranslated('wallet', context)),
      body: RefreshIndicator(
        onRefresh: () async {
          final provider =
              Provider.of<TransactionProvider>(context, listen: false);
          // Refresh balance (available / pending / withdrawn) and history.
          await Future.wait([
            Provider.of<ProfileProvider>(context, listen: false)
                .getSellerInfo(),
            provider.getTransactionList(
              context,
              _statusFromIndex(provider.transactionTypeIndex),
              '',
              '',
            ),
          ]);
        },
        color: _purple,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const WithdrawBalanceWidget(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                    child: Text(
                      getTranslated('withdraw_history', context) ??
                          'Withdraw History',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 42,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: const [
                        _WalletFilterChip(text: 'all', index: 0),
                        _WalletFilterChip(text: 'pending', index: 1),
                        _WalletFilterChip(text: 'approved', index: 2),
                        _WalletFilterChip(text: 'denied', index: 3),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Consumer<TransactionProvider>(
                    builder: (context, transactionProvider, child) {
                      if (transactionProvider.transactionList == null) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Center(
                            child: CircularProgressIndicator(
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(_purple),
                            ),
                          ),
                        );
                      }
                      if (transactionProvider.transactionList!.isEmpty) {
                        return const SizedBox(
                          height: 220,
                          child: NoDataScreen(),
                        );
                      }
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount:
                            transactionProvider.transactionList!.length,
                        itemBuilder: (context, index) => _WalletTxnCard(
                          transaction:
                              transactionProvider.transactionList![index],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _statusFromIndex(int index) {
    switch (index) {
      case 1:
        return 'pending';
      case 2:
        return 'approve';
      case 3:
        return 'deny';
      default:
        return 'all';
    }
  }
}

class _WalletFilterChip extends StatelessWidget {
  final String text;
  final int index;

  const _WalletFilterChip({required this.text, required this.index});

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, _) {
        final selected = provider.transactionTypeIndex == index;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => provider.setIndex(context, index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF6236B8) : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: selected
                      ? const Color(0xFF6236B8)
                      : const Color(0xFFE6E6E6),
                ),
              ),
              child: Text(
                getTranslated(text, context) ?? text,
                style: TextStyle(
                  color: selected ? Colors.white : const Color(0xFF666666),
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WalletTxnCard extends StatelessWidget {
  final TransactionModel transaction;

  const _WalletTxnCard({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final approved = transaction.approved ?? 0;
    final statusKey = approved == 1
        ? 'approved'
        : approved == 2
            ? 'denied'
            : 'pending';
    final statusColor = approved == 1
        ? const Color(0xFF2E7D32)
        : approved == 2
            ? const Color(0xFFD32F2F)
            : const Color(0xFF6236B8);
    final statusBg = approved == 1
        ? const Color(0xFFE8F5E9)
        : approved == 2
            ? const Color(0xFFFFEBEE)
            : const Color(0xFFF3E8FF);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEEEEEE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${getTranslated('transaction_id', context) ?? 'Transaction'}# ${transaction.id}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E8FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  PriceConverter.convertPrice(context, transaction.amount),
                  style: const TextStyle(
                    color: Color(0xFF6236B8),
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          if (transaction.transactionNote?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 10),
            Text(
              '${getTranslated('note', context) ?? 'Note'}: ${transaction.transactionNote!.trim()}',
              style: TextStyle(
                fontSize: 12.5,
                color: approved == 2
                    ? const Color(0xFFD32F2F)
                    : const Color(0xFF555555),
                height: 1.35,
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF0F0F0)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  transaction.createdAt != null
                      ? DateConverter.localDateToIsoStringAMPM(
                          DateTime.parse(transaction.createdAt!),
                        )
                      : '-',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF8A8A8A),
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      approved == 1
                          ? Icons.check_circle_rounded
                          : approved == 2
                              ? Icons.cancel_rounded
                              : Icons.schedule_rounded,
                      size: 14,
                      color: statusColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      getTranslated(statusKey, context) ?? statusKey,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
