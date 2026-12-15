import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/seller_info.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/provider/shop_info_provider.dart';
import 'package:sixvalley_vendor_app/provider/shop_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';

class BusinessDetailsScreen extends StatefulWidget {
  const BusinessDetailsScreen({Key? key}) : super(key: key);

  @override
  State<BusinessDetailsScreen> createState() => _BusinessDetailsScreenState();
}

class _BusinessDetailsScreenState extends State<BusinessDetailsScreen> {
  static const Color _purple = Color(0xFF6236B8);
  static const Color _bg = Color(0xFFF7F5FB);
  static const Color _card = Colors.white;
  static const Color _label = Color(0xFF8B8B9A);
  static const Color _value = Color(0xFF1A1A1A);
  static const Color _border = Color(0xFFEDE8F5);

  final Set<String> _failedImageUrls = {};

  void _onImageFailed(String url) {
    if (url.isEmpty || _failedImageUrls.contains(url)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _failedImageUrls.add(url));
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final profile = Provider.of<ProfileProvider>(context, listen: false);
      final shop = Provider.of<ShopProvider>(context, listen: false);
      final seller = Provider.of<SellerProvider>(context, listen: false);

      if (profile.userInfoModel == null) {
        await profile.getSellerInfo();
      }
      await shop.getShopInfo();
      if (!mounted) return;
      await seller.getSellerCategory(context, 'en');
      final user = profile.userInfoModel;
      if (user?.sellerCategoryId != null &&
          (seller.sellerCategoryList?.isNotEmpty ?? false)) {
        final index = seller.sellerCategoryList!
            .indexWhere((e) => e.id == user!.sellerCategoryId);
        if (index != -1) {
          await seller.getSellerSubCategoryList(
            index,
            forUpdate: true,
            id: user?.sellerSubCategoryId,
          );
        }
      }
      if (mounted) setState(() {});
    });
  }

  String _text(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty || v.toLowerCase() == 'null' || v == '-') return '';
    return v;
  }

  bool _has(String? value) => _text(value).isNotEmpty;

  bool _hasImage(String? path) {
    final v = _text(path);
    if (v.isEmpty) return false;
    final lower = v.toLowerCase();
    if (lower == 'def.png' ||
        lower == 'undefined' ||
        lower == 'n/a' ||
        lower == 'na' ||
        lower == '0' ||
        lower == 'false' ||
        lower == '[]' ||
        lower == '{}') {
      return false;
    }
    if (v.endsWith('/') || v.endsWith('\\')) return false;
    return true;
  }

  String _categoryName(SellerProvider seller, SellerModel? user) {
    final list = seller.sellerCategoryList ?? [];
    for (final item in list) {
      if (item.id == user?.sellerCategoryId) return item.name ?? '';
    }
    return '';
  }

  String _subCategoryName(SellerProvider seller, SellerModel? user) {
    final list = seller.sellerSubCategoryList ?? [];
    for (final item in list) {
      if (item.id == user?.sellerSubCategoryId) return item.name ?? '';
    }
    if ((user?.sellerSubCategoryIds ?? []).isNotEmpty) {
      final names = <String>[];
      for (final id in user!.sellerSubCategoryIds!) {
        for (final item in list) {
          if (item.id == id && (item.name ?? '').isNotEmpty) {
            names.add(item.name!);
          }
        }
      }
      if (names.isNotEmpty) return names.join(', ');
    }
    return '';
  }

  String? _resolveImageUrl(String? path, {String? base}) {
    if (!_hasImage(path)) return null;
    final value = path!.trim();
    if (value.startsWith('http')) return value;
    if (base == null || base.isEmpty) return value;
    final cleanedBase = base.endsWith('/')
        ? base.substring(0, base.length - 1)
        : base;
    final cleanedPath =
        value.startsWith('/') ? value.substring(1) : value;
    return '$cleanedBase/$cleanedPath';
  }

  String _cleanLabel(String? key, String fallback) {
    final raw = getTranslated(key ?? '', context) ?? fallback;
    return raw
        .replaceAll(RegExp(r'\s*\(Optional\)', caseSensitive: false), '')
        .replaceAll(RegExp(r'\s*\(वैकल्पिक\)'), '')
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              size: 20, color: Color(0xFF1A1A1A)),
        ),
        title: Text(
          getTranslated('business_details', context) ?? 'Business Details',
          style: const TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Consumer3<ProfileProvider, ShopProvider, SellerProvider>(
        builder: (context, profile, shopProvider, sellerProvider, _) {
          final user = profile.userInfoModel;
          if (user == null) {
            return const Center(
              child: CircularProgressIndicator(color: _purple),
            );
          }

          final splash = Provider.of<SplashProvider>(context, listen: false);
          final shop = shopProvider.shopModel;
          final businessName = _text(
            shop?.name?.isNotEmpty == true ? shop!.name : user.shopName,
          );
          final category = _categoryName(sellerProvider, user);
          final subcategory = _subCategoryName(sellerProvider, user);
          final logoUrl = _resolveImageUrl(
                shop?.image,
                base: splash.baseUrls?.shopImageUrl ??
                    splash.baseUrls?.sellerImageUrl,
              ) ??
              _resolveImageUrl(
                user.image,
                base: splash.baseUrls?.sellerImageUrl,
              );
          final aadharFrontRaw = _resolveImageUrl(
            user.aadharFrontImage,
            base: splash.baseUrls?.sellerImageUrl,
          );
          final aadharBackRaw = _resolveImageUrl(
            user.aadharBackImage,
            base: splash.baseUrls?.sellerImageUrl,
          );
          final aadharFront =
              (aadharFrontRaw != null && !_failedImageUrls.contains(aadharFrontRaw))
                  ? aadharFrontRaw
                  : null;
          final aadharBack =
              (aadharBackRaw != null && !_failedImageUrls.contains(aadharBackRaw))
                  ? aadharBackRaw
                  : null;
          final hasAadhaarDocs = aadharFront != null || aadharBack != null;
          final address = _text(user.address ?? shop?.address);
          final area = _text(user.area);
          final city = _text(user.city);
          final state = _text(user.state);
          final zip = _text(user.zipCode);

          return RefreshIndicator(
            color: _purple,
            onRefresh: () async {
              await profile.getSellerInfo();
              await shopProvider.getShopInfo();
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                _heroCard(
                  businessName: businessName.isEmpty
                      ? (getTranslated('artist', context) ?? 'Artist')
                      : businessName,
                  category: category,
                  subcategory: subcategory,
                  logoUrl: logoUrl,
                ),
                if (_has(user.panCard) ||
                    _has(user.gst) ||
                    _has(user.aadharNumber)) ...[
                  const SizedBox(height: 16),
                  _sectionCard(
                    title: getTranslated('identity_documents', context) ??
                        'Identity & Documents',
                    icon: Icons.badge_outlined,
                    children: [
                      if (_has(user.panCard))
                        _fieldTile(
                          icon: Icons.badge_outlined,
                          label: getTranslated('pan_card_no', context) ??
                              'Pan Card No',
                          value: _text(user.panCard),
                          isEmpty: false,
                        ),
                      if (_has(user.panCard) &&
                          (_has(user.gst) || _has(user.aadharNumber)))
                        _divider(),
                      if (_has(user.gst))
                        _fieldTile(
                          icon: Icons.receipt_long_outlined,
                          label: getTranslated('gst_no', context) ?? 'GST No',
                          value: _text(user.gst),
                          isEmpty: false,
                        ),
                      if (_has(user.gst) && _has(user.aadharNumber))
                        _divider(),
                      if (_has(user.aadharNumber))
                        _fieldTile(
                          icon: Icons.credit_card_outlined,
                          label: getTranslated('aadhaar_no', context) ??
                              'Aadhaar No',
                          value: _text(user.aadharNumber),
                          isEmpty: false,
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                _sectionCard(
                  title: getTranslated('address', context) ?? 'Address',
                  icon: Icons.location_on_outlined,
                  children: [
                    _addressBlock(
                      address: address,
                      area: area,
                      city: city,
                      state: state,
                      zip: zip,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _miniStat(
                            label: getTranslated('city', context) ?? 'City',
                            value: city.isEmpty ? '-' : city,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _miniStat(
                            label: getTranslated('state', context) ?? 'State',
                            value: state.isEmpty ? '-' : state,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _miniStat(
                            label:
                                getTranslated('zip_code', context) ?? 'Zip',
                            value: zip.isEmpty ? '-' : zip,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _sectionCard(
                  title: getTranslated('category', context) ?? 'Category',
                  icon: Icons.category_outlined,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _chip(
                          category.isEmpty
                              ? (getTranslated('not_provided', context) ??
                                  'Not provided')
                              : category,
                          filled: category.isNotEmpty,
                        ),
                        if (subcategory.isNotEmpty)
                          _chip(subcategory, filled: false),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _sectionCard(
                  title: getTranslated('business_artist_logo', context) ??
                      'Business/Artist Logo',
                  icon: Icons.image_outlined,
                  children: [
                    _logoPreview(logoUrl),
                  ],
                ),
                if (hasAadhaarDocs) ...[
                  const SizedBox(height: 16),
                  _sectionCard(
                    title: getTranslated('aadhaar_documents', context) ??
                        'Aadhaar Documents',
                    icon: Icons.photo_library_outlined,
                    children: [
                      Row(
                        children: [
                          if (aadharFront != null)
                            Expanded(
                              child: _docImage(
                                label:
                                    getTranslated('front', context) ?? 'Front',
                                url: aadharFront,
                              ),
                            ),
                          if (aadharFront != null && aadharBack != null)
                            const SizedBox(width: 12),
                          if (aadharBack != null)
                            Expanded(
                              child: _docImage(
                                label:
                                    getTranslated('back', context) ?? 'Back',
                                url: aadharBack,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _heroCard({
    required String businessName,
    required String category,
    required String subcategory,
    required String? logoUrl,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: _purple.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [
                  _purple.withOpacity(0.12),
                  _purple.withOpacity(0.04),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: _border),
            ),
            clipBehavior: Clip.antiAlias,
            child: logoUrl == null
                ? const Icon(Icons.storefront_rounded,
                    color: _purple, size: 32)
                : CachedNetworkImage(
                    imageUrl: logoUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => const Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (_, __, ___) => const Icon(
                      Icons.storefront_rounded,
                      color: _purple,
                      size: 32,
                    ),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  businessName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: _value,
                    height: 1.25,
                  ),
                ),
                if (category.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    subcategory.isNotEmpty
                        ? '$category • $subcategory'
                        : category,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: _label,
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: _purple),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _value,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _fieldTile({
    required IconData icon,
    required String label,
    required String value,
    required bool isEmpty,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: _label),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: _label,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14.5,
                    color: isEmpty ? const Color(0xFFB0B0BC) : _value,
                    fontWeight: isEmpty ? FontWeight.w500 : FontWeight.w600,
                    fontStyle: isEmpty ? FontStyle.italic : FontStyle.normal,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Divider(height: 1, color: Color(0xFFF0ECF7)),
    );
  }

  Widget _addressBlock({
    required String address,
    required String area,
    required String city,
    required String state,
    required String zip,
  }) {
    final lines = <String>[
      if (address.isNotEmpty) address,
      if (area.isNotEmpty) area,
      if ([city, state, zip].any((e) => e.isNotEmpty))
        [city, state, zip].where((e) => e.isNotEmpty).join(', '),
    ];

    if (lines.isEmpty) {
      return Text(
        getTranslated('not_provided', context) ?? 'Not provided',
        style: const TextStyle(
          fontSize: 14,
          color: Color(0xFFB0B0BC),
          fontStyle: FontStyle.italic,
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F7FC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF0ECF7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: lines
            .map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  line,
                  style: const TextStyle(
                    fontSize: 14,
                    color: _value,
                    fontWeight: FontWeight.w500,
                    height: 1.45,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _miniStat({required String label, required String value}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F7FC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF0ECF7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: _label,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: _value,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String text, {required bool filled}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: filled ? _purple.withOpacity(0.1) : const Color(0xFFF3F1F7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: filled ? _purple.withOpacity(0.25) : const Color(0xFFE8E4F0),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: filled ? _purple : const Color(0xFF6B6B7A),
        ),
      ),
    );
  }

  Widget _logoPreview(String? url) {
    return Container(
      height: 160,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF9F7FC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF0ECF7)),
      ),
      clipBehavior: Clip.antiAlias,
      child: url == null
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.image_not_supported_outlined,
                    size: 36, color: Colors.grey.shade400),
                const SizedBox(height: 8),
                Text(
                  getTranslated('no_image', context) ?? 'No image',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                ),
              ],
            )
          : CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.contain,
              width: double.infinity,
              placeholder: (_, __) => const Center(
                child: CircularProgressIndicator(strokeWidth: 2, color: _purple),
              ),
              errorWidget: (_, __, ___) => const Center(
                child: Icon(Icons.broken_image_outlined, color: Colors.grey),
              ),
            ),
    );
  }

  Widget _docImage({required String label, required String url}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: _label,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 110,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFF9F7FC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFF0ECF7)),
          ),
          clipBehavior: Clip.antiAlias,
          child: CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            placeholder: (_, __) => const Center(
              child: CircularProgressIndicator(strokeWidth: 2, color: _purple),
            ),
            errorWidget: (_, __, ___) {
              _onImageFailed(url);
              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }
}
