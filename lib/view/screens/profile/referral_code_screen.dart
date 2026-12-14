import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/referral_history_model.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/view/base/custom_loader.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:url_launcher/url_launcher.dart';

class ReferralCodeScreen extends StatefulWidget {
  const ReferralCodeScreen({Key? key}) : super(key: key);

  @override
  State<ReferralCodeScreen> createState() => _ReferralCodeScreenState();
}

class _ReferralCodeScreenState extends State<ReferralCodeScreen> {
  static const Color _purple = Color(0xFF6236B8);
  static const Color _orange = Color(0xFFE67E22);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final profile = Provider.of<ProfileProvider>(context, listen: false);
    await Future.wait([
      profile.getSellerInfo(),
      profile.getReferralHistory(),
    ]);
  }

  Future<void> _copyCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    showCustomSnackBar(
      getTranslated('referral_code_copied', context) ?? 'Referral code copied',
      context,
      isError: false,
      isToaster: true,
    );
  }

  Future<void> _shareCode(String code) async {
    final playStoreLink = AppConstants.playStoreUrl;
    final message = (getTranslated('referral_share_message', context)
                ?.replaceAll('{code}', code)
                .replaceAll('{link}', playStoreLink) ??
            'Join Bookaart using my referral code: $code\n\nDownload the app: $playStoreLink');

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.copy_rounded, color: _purple),
                title: Text(getTranslated('copy_code', context) ?? 'Copy Code'),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  await Clipboard.setData(ClipboardData(text: message));
                  if (!mounted) return;
                  showCustomSnackBar(
                    getTranslated('referral_code_copied', context) ??
                        'Referral code copied',
                    context,
                    isError: false,
                    isToaster: true,
                  );
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.chat_rounded, color: Color(0xFF25D366)),
                title: Text(
                  getTranslated('share_via_whatsapp', context) ?? 'WhatsApp',
                ),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  final uri = Uri.parse(
                    'https://wa.me/?text=${Uri.encodeComponent(message)}',
                  );
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.sms_outlined, color: _orange),
                title: Text(getTranslated('share_via_sms', context) ?? 'SMS'),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  final uri = Uri.parse(
                    'sms:?body=${Uri.encodeComponent(message)}',
                  );
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    try {
      final date = DateTime.parse(raw).toLocal();
      return DateFormat('dd MMM yyyy').format(date);
    } catch (_) {
      return raw;
    }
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
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF1A1A1A),
            size: 20,
          ),
        ),
        title: Text(
          getTranslated('referral_code', context) ?? 'Referral Code',
          style: const TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Consumer<ProfileProvider>(
        builder: (context, profile, _) {
          final isLoading =
              (profile.isLoading && profile.userInfoModel == null) ||
                  (profile.isReferralHistoryLoading &&
                      profile.referralHistory == null);

          if (isLoading) {
            return const Center(child: CustomLoader());
          }

          final seller = profile.userInfoModel;
          final history = profile.referralHistory;
          final code =
              history?.referralCode ?? seller?.displayReferralCode ?? '';
          final vendors = history?.referredVendors ?? [];

          if (code.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  getTranslated('referral_code_not_available', context) ??
                      'Referral code is not available yet.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF9E9E9E),
                    fontSize: 15,
                  ),
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadData,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                _buildHeroCard(code),
                const SizedBox(height: 15),
                _buildActionButton(
                  icon: Icons.copy_rounded,
                  label: getTranslated('copy_code', context) ?? 'Copy Code',
                  color: _purple,
                  onTap: () => _copyCode(code),
                ),
                const SizedBox(height: 12),
                _buildActionButton(
                  icon: Icons.share_rounded,
                  label: getTranslated('share_code', context) ?? 'Share Code',
                  color: _orange,
                  outlined: true,
                  onTap: () => _shareCode(code),
                ),
                const SizedBox(height: 10),
                _buildInfoCard(context),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        getTranslated('referred_vendors', context) ??
                            'Referred Artist',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                    if ((history?.referredVendorsCount ?? 0) > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _purple.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${history?.referredVendorsCount ?? vendors.length}',
                          style: const TextStyle(
                            color: _purple,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (vendors.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F8F8),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFEEEEEE)),
                    ),
                    child: Text(
                      getTranslated('no_referred_vendors', context) ??
                          'No referred Artist yet.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF9E9E9E),
                        fontSize: 14,
                      ),
                    ),
                  )
                else
                  ...vendors.map(_buildVendorCard),
                const SizedBox(height: 15),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeroCard(String code) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_purple, Color(0xFF8B5CF6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _purple.withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.card_giftcard_rounded,
              color: Colors.white,
              size: 36,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            getTranslated('your_referral_code', context) ??
                'Your Referral Code',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              code,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _purple,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVendorCard(ReferredVendor vendor) {
    final status = (vendor.status ?? '').toLowerCase();
    final statusColor = status == 'approved'
        ? const Color(0xFF2E7D32)
        : status == 'pending'
            ? const Color(0xFFE67E22)
            : const Color(0xFF757575);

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: _purple.withOpacity(0.12),
                child: Text(
                  (vendor.name?.isNotEmpty == true ? vendor.name![0] : 'V')
                      .toUpperCase(),
                  style: const TextStyle(
                    color: _purple,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vendor.name?.trim().isNotEmpty == true
                          ? vendor.name!.trim()
                          : '-',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      vendor.phone ?? '',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF757575),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  vendor.status ?? '-',
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if ((vendor.shopName ?? '').isNotEmpty)
            _vendorMetaRow(
              Icons.storefront_outlined,
              '${getTranslated('referral_shop', context) ?? 'Shop'}: ${vendor.shopName}',
            ),
          if ((vendor.email ?? '').isNotEmpty) ...[
            const SizedBox(height: 6),
            _vendorMetaRow(Icons.email_outlined, vendor.email!),
          ],
          const SizedBox(height: 6),
          _vendorMetaRow(
            Icons.calendar_today_outlined,
            '${getTranslated('registered_on', context) ?? 'Registered'}: ${_formatDate(vendor.registeredAt)}',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${getTranslated('bonus_earned', context) ?? 'Bonus Earned'}: ₹${(vendor.bonusEarned ?? 0).toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: _purple,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              if ((vendor.isSubscribed ?? 0) == 1)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    getTranslated('subscribed', context) ?? 'Subscribed',
                    style: const TextStyle(
                      color: Color(0xFF2E7D32),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _vendorMetaRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF9E9E9E)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF6B6B6B),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    bool outlined = false,
  }) {
    return SizedBox(
      height: 52,
      child: outlined
          ? OutlinedButton.icon(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: color, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: Icon(icon, color: color),
              label: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : ElevatedButton.icon(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: Icon(icon, color: Colors.white),
              label: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: _purple, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              getTranslated('referral_info_message', context) ??
                  'Share your referral code with friends. When they register using your code, you can earn referral rewards.',
              style: const TextStyle(
                color: Color(0xFF4A4A4A),
                fontSize: 14,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
