import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/view/screens/Subcriptionplans/purchasepllan_history.dart';
import 'package:sixvalley_vendor_app/view/screens/Subcriptionplans/subscription_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/langulage/change_language.dart';
import 'package:sixvalley_vendor_app/view/screens/menu/widget/sign_out_confirmation_dialog.dart';
import 'package:sixvalley_vendor_app/view/screens/more/html_view_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/profile/business_details_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/profile/change_password_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/profile/profile_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/profile/profile_view_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/wallet/wallet_screen.dart';

class ProfileMenuScreen extends StatefulWidget {
  final bool showBackButton;

  const ProfileMenuScreen({Key? key, this.showBackButton = true})
      : super(key: key);

  @override
  State<ProfileMenuScreen> createState() => _ProfileMenuScreenState();
}

/// Kept for backward compatibility with existing imports.
class MenuBottomSheet extends ProfileMenuScreen {
  const MenuBottomSheet({Key? key}) : super(key: key);
}

class _ProfileMenuScreenState extends State<ProfileMenuScreen> {
  static const Color _logoutRed = Color(0xFFE53935);
  static const Color _orange = Color(0xFFE67E22);
  static const Color _editBrown = Color(0xFF8D6E63);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = Provider.of<ProfileProvider>(context, listen: false);
      if (profile.userInfoModel == null) {
        profile.getSellerInfo();
      }
    });
  }

  String _formatPhone(String? phone) {
    if (phone == null || phone.isEmpty) return '';
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    String local = digits;
    if (digits.length == 12 && digits.startsWith('91')) {
      local = digits.substring(2);
    }
    if (local.length == 10) {
      return '+91 ${local.substring(0, 5)} ${local.substring(5)}';
    }
    return phone.startsWith('+') ? phone : '+$phone';
  }

  void _openScreen(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final splash = Provider.of<SplashProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: widget.showBackButton,
        leading: widget.showBackButton
            ? IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Color(0xFF1A1A1A),
                  size: 20,
                ),
              )
            : null,
        title: Text(
          getTranslated('profile', context) ?? 'Profile',
          style: const TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Consumer<ProfileProvider>(
        builder: (context, profile, _) {
          final seller = profile.userInfoModel;
          final name = '${seller?.fName ?? ''} ${seller?.lName ?? ''}'.trim();
          final phone = _formatPhone(seller?.phone);
          final imageUrl = seller?.image != null && seller!.image!.isNotEmpty
              ? '${splash.baseUrls!.sellerImageUrl}/${seller.image}'
              : null;

          return Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Row(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 78,
                          height: 78,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _orange,
                            border: Border.all(color: _orange, width: 2),
                          ),
                          child: ClipOval(
                            child: imageUrl != null
                                ? CachedNetworkImage(
                                    imageUrl: imageUrl,
                                    fit: BoxFit.cover,
                                    placeholder: (_, __) => const Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    ),
                                    errorWidget: (_, __, ___) => const Icon(
                                      Icons.person,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                  )
                                : const Icon(
                                    Icons.person,
                                    color: Colors.white,
                                    size: 36,
                                  ),
                          ),
                        ),
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: GestureDetector(
                            onTap: () => _openScreen(const ProfileScreen()),
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: _editBrown,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.edit,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name.isEmpty
                                ? (getTranslated('artist', context) ?? 'Artist')
                                : name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          if (phone.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              phone,
                              style: const TextStyle(
                                fontSize: 14,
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
              const Divider(height: 1, color: Color(0xFFEEEEEE)),
              Expanded(
                child: RefreshIndicator(
                  color: _orange,
                  onRefresh: () => profile.getSellerInfo(),
                  child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  children: [
                    _buildMenuItem(
                      icon: Icons.person_outline,
                      title: getTranslated('basic_details', context) ??
                          'Basic Details',
                      onTap: () => _openScreen(const ProfileScreen()),
                    ),
                    _buildMenuItem(
                      icon: Icons.storefront_outlined,
                      title: getTranslated('business_details', context) ??
                          'Business Details',
                      onTap: () =>
                          _openScreen(const BusinessDetailsScreen()),
                    ),
                    _buildMenuItem(
                      icon: Icons.calendar_month_outlined,
                      title: getTranslated('portfolio', context) ?? 'Portfolio',
                      onTap: () => _openScreen(const ProfileScreenView()),
                    ),
                    _buildMenuItem(
                      icon: Icons.card_membership_outlined,
                      title: getTranslated('Subscription_Plans', context) ??
                          'Subscription',
                      onTap: () => _openScreen(const SubscriptionScreen()),
                    ),
                    _buildMenuItem(
                      icon: Icons.history,
                      title: getTranslated('Plan_History', context) ??
                          'Subscription Plan History',
                      onTap: () => _openScreen(const PlanHistoryPage()),
                    ),
                    _buildMenuItem(
                      icon: Icons.account_balance_wallet_outlined,
                      title: getTranslated('wallet', context) ?? 'Wallet',
                      onTap: () => _openScreen(const WalletScreen()),
                    ),
                    _buildMenuItem(
                      icon: Icons.lock_outline,
                      title: getTranslated('change_password', context) ?? 'Change Password',
                      onTap: () => _openScreen(const ChangePasswordScreen()),
                    ),
                    _buildMenuItem(
                      icon: Icons.language_outlined,
                      title: getTranslated('language', context) ?? 'Language',
                      onTap: () => _openScreen(const ChooseLanguageScreen()),
                    ),
                    _buildMenuItem(
                      icon: Icons.shield_outlined,
                      title: getTranslated('privacy_policy', context) ??
                          'Privacy Policy',
                      onTap: () => _openScreen(
                        HtmlViewScreen(
                          title: getTranslated('privacy_policy', context),
                          url: splash.configModel!.privacyPolicy,
                        ),
                      ),
                    ),
                    _buildMenuItem(
                      icon: Icons.headset_mic_outlined,
                      title: getTranslated('terms_and_condition', context) ??
                          'Terms & Conditions',
                      onTap: () => _openScreen(
                        HtmlViewScreen(
                          title: getTranslated('terms_and_condition', context),
                          url: splash.configModel!.termsConditions,
                        ),
                      ),
                    ),
                    _buildDeleteAccountItem(),
                    _buildLogoutItem(),
                    SizedBox(
                      height: 30,
                    )
                  ],
                ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
          leading: Icon(icon, color: const Color(0xFF4A4A4A), size: 22),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1A1A1A),
            ),
          ),
          trailing: const Icon(
            Icons.chevron_right,
            color: Color(0xFFBDBDBD),
            size: 22,
          ),
        ),
        const Divider(
            height: 1, indent: 20, endIndent: 20, color: Color(0xFFEEEEEE)),
      ],
    );
  }

  Widget _buildDeleteAccountItem() {
    return Column(
      children: [
        ListTile(
          onTap: () => showCupertinoModalPopup(
            context: context,
            builder: (_) =>
                const SignOutConfirmationDialog(isDelete: true),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
          leading: const Icon(Icons.delete_outline, color: _logoutRed, size: 22),
          title: Text(
            getTranslated('delete_account', context) ?? 'Delete Account',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: _logoutRed,
            ),
          ),
        ),
        const Divider(
            height: 1, indent: 20, endIndent: 20, color: Color(0xFFEEEEEE)),
      ],
    );
  }

  Widget _buildLogoutItem() {
    return ListTile(
      onTap: () => showCupertinoModalPopup(
        context: context,
        builder: (_) => const SignOutConfirmationDialog(),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: const Icon(Icons.logout, color: _logoutRed, size: 22),
      title: Text(
        getTranslated('logout', context) ?? 'Logout',
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: _logoutRed,
        ),
      ),
    );
  }
}
