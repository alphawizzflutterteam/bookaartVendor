import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/manage_service_model.dart';
import 'package:sixvalley_vendor_app/data/model/response/seller_info.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/provider/shop_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/view/base/custom_image.dart';
import 'package:sixvalley_vendor_app/view/screens/profile/profile_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/profile/widget/work_video_thumb.dart';
import 'package:url_launcher/url_launcher.dart';

import 'PdfView.dart';

class ProfileScreenView extends StatefulWidget {
  const ProfileScreenView({Key? key}) : super(key: key);

  @override
  State<ProfileScreenView> createState() => _ProfileScreenViewState();
}

class _ProfileScreenViewState extends State<ProfileScreenView> {
  static const Color _purple = Color(0xFF6236B8);
  static const Color _orange = Color(0xFFE67E22);

  @override
  void initState() {
    super.initState();
    final profile = Provider.of<ProfileProvider>(context, listen: false);
    if (profile.userInfoModel == null) {
      profile.getSellerInfo();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final seller = Provider.of<SellerProvider>(context, listen: false);
      await seller.getService();
      if (mounted) {
        await seller.getSellerCategory(context, 'en');
      }
    });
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
          getTranslated('portfolio', context) ?? 'Portfolio',
          style: const TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
            icon: const Icon(Icons.edit_outlined, size: 18, color: _purple),
            label: Text(
              getTranslated('edit', context) ?? 'Edit',
              style: const TextStyle(
                color: _purple,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Consumer<ProfileProvider>(
        builder: (context, profile, _) {
          if (profile.userInfoModel == null) {
            return const Center(
              child: CircularProgressIndicator(color: _purple),
            );
          }
          final user = profile.userInfoModel!;
          final sellerProvider = Provider.of<SellerProvider>(context);
          final services = sellerProvider.manageServiceList ?? [];

          return RefreshIndicator(
            color: _purple,
            onRefresh: () async {
              final seller =
                  Provider.of<SellerProvider>(context, listen: false);
              await Future.wait([
                profile.getSellerInfo(),
                seller.getService(),
              ]);
            },
            child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _profileHeader(context, user, sellerProvider, services),
                const SizedBox(height: 24),
                _sectionTitle(getTranslated('about', context) ?? 'About'),
                const SizedBox(height: 8),
                Text(
                  (user.description ?? '').trim().isEmpty
                      ? (getTranslated('no_description_yet', context) ??
                          'No description added yet.')
                      : _wrapLongText(user.description!.trim()),
                  softWrap: true,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.55,
                    color: Color(0xFF757575),
                  ),
                ),
                const SizedBox(height: 24),
                _sectionTitle(getTranslated('address', context) ?? 'Address'),
                const SizedBox(height: 10),
                _addressMap(context, user),
                if (user.availability != null &&
                    user.availability!.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _sectionTitle(
                      getTranslated('availability', context) ?? 'Availability'),
                  const SizedBox(height: 12),
                  ...user.availability!.map((slot) => _availabilityCard(slot)),
                ],
                const SizedBox(height: 10),
                _sectionTitle(
                    getTranslated('certificates', context) ?? 'Certificates'),
                const SizedBox(height: 10),
                _certificatesSection(user),
                const SizedBox(height: 10),
                _sectionTitle(getTranslated('works', context) ?? 'Works'),
                const SizedBox(height: 10),
                _worksSection(user),
                const SizedBox(height: 20),
              ],
            ),
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: Color(0xFF1A1A1A),
      ),
    );
  }

  Widget _profileHeader(
    BuildContext context,
    SellerModel user,
    SellerProvider sellerProvider,
    List<ManageServiceModel> services,
  ) {
    final splash = Provider.of<SplashProvider>(context, listen: false);
    final name = '${user.fName ?? ''} ${user.lName ?? ''}'.trim();
    final category = _resolveCategoryLabel(sellerProvider, user);
    final rating = _averageRating(services);
    final phone = user.phone ?? '-';
    final imageUrl = '${splash.baseUrls!.sellerImageUrl}/${user.image ?? ''}';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CustomImage(
            width: 72,
            height: 72,
            fit: BoxFit.cover,
            image: imageUrl,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name.isEmpty ? 'Artist' : name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                  ),
                  if (rating > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star,
                              size: 14, color: Color(0xFFFFB300)),
                          const SizedBox(width: 4),
                          Text(
                            rating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.phone_outlined, size: 16, color: _orange),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      phone.startsWith('+') ? phone : '+91 $phone',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF757575),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F0F0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF4A4A4A),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Padding(
          padding: const EdgeInsets.only(top: 28),
          child: _socialLinksRow(user),
        ),
      ],
    );
  }

  Widget _socialLinksRow(SellerModel user) {
    final links = user.socialLinks ?? [];
    if (links.isEmpty) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _socialIcon(Icons.facebook, const Color(0xFF1877F2), null),
          const SizedBox(width: 6),
          _socialIcon(Icons.camera_alt_outlined, const Color(0xFFE1306C), null),
          const SizedBox(width: 6),
          _socialIcon(Icons.alternate_email, const Color(0xFF1DA1F2), null),
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: links.take(3).map((link) {
        IconData icon = Icons.link;
        Color color = _purple;
        final name = (link.name ?? '').toLowerCase();
        if (name.contains('facebook')) {
          icon = Icons.facebook;
          color = const Color(0xFF1877F2);
        } else if (name.contains('instagram')) {
          icon = Icons.camera_alt_outlined;
          color = const Color(0xFFE1306C);
        } else if (name.contains('twitter') ||
            name.contains('x.com') ||
            name == 'x') {
          icon = Icons.alternate_email;
          color = const Color(0xFF1DA1F2);
        }
        return Padding(
          padding: const EdgeInsets.only(left: 6),
          child: _socialIcon(icon, color, link.link),
        );
      }).toList(),
    );
  }

  Widget _socialIcon(IconData icon, Color color, String? url) {
    return GestureDetector(
      onTap: url != null && url.isNotEmpty
          ? () =>
              launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)
          : null,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE8E8E8)),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }

  Widget _addressMap(BuildContext context, SellerModel user) {
    final address = user.address?.trim().isNotEmpty == true
        ? user.address!
        : _formatFullAddress(user);

    return _AddressMapPreview(
      address: address,
      onExpand:
          address.trim().isEmpty ? null : () => _openAddressInMaps(address),
    );
  }

  Future<void> _openAddressInMaps(String address) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(address)}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  /// Breaks long unbroken strings so About text wraps instead of overflowing.
  String _wrapLongText(String text) {
    return text.replaceAllMapped(
      RegExp(r'(\S{20})'),
      (match) => '${match[1]}\u200B',
    );
  }

  Widget _availabilityCard(Availability slot) {
    String dateLabel = slot.date ?? '';
    try {
      final parsed = DateTime.parse(slot.date!);
      dateLabel = DateFormat('dd MMMM yyyy').format(parsed);
    } catch (_) {}

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _orange.withValues(alpha: 0.45)),
        color: _orange.withValues(alpha: 0.04),
      ),
      child: Row(
        children: [
          Icon(Icons.calendar_today_outlined, size: 18, color: _orange),
          const SizedBox(width: 8),
          Text(
            dateLabel,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const Spacer(),
          Icon(Icons.access_time, size: 18, color: _orange),
          const SizedBox(width: 6),
          Text(
            '${slot.from ?? ''} - ${slot.to ?? ''}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF4A4A4A),
            ),
          ),
        ],
      ),
    );
  }

  static const List<String> _videoExtensions = [
    'mp4',
    'mov',
    'avi',
    'mkv',
    'webm',
    '3gp',
  ];

  static const List<String> _imageExtensions = [
    'jpg',
    'jpeg',
    'png',
    'webp',
    'gif',
  ];

  bool _isVideoUrl(String path) {
    final clean = path.toLowerCase().split('?').first;
    return _videoExtensions.any((ext) => clean.endsWith('.$ext'));
  }

  bool _isImageUrl(String path) {
    final clean = path.toLowerCase().split('?').first;
    return _imageExtensions.any((ext) => clean.endsWith('.$ext'));
  }

  bool _isPdfUrl(String path) {
    final clean = path.toLowerCase().split('?').first;
    return clean.endsWith('.pdf');
  }

  Widget _certificatesSection(SellerModel user) {
    final files = user.pdf ?? [];
    if (files.isEmpty) {
      return Text(
        getTranslated('no_certificate_yet', context) ??
            'No certificate uploaded yet.',
        style: const TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
      );
    }

    return Column(
      children: files.map((fileUrl) {
        final fileName = fileUrl.split('/').last;
        final isImage = _isImageUrl(fileUrl);
        final isPdf = _isPdfUrl(fileUrl) || !isImage;
        String dateLabel = '';
        if (user.updatedAt != null) {
          try {
            dateLabel = DateFormat('MMMM dd, yyyy')
                .format(DateTime.parse(user.updatedAt!));
          } catch (_) {}
        }

        return GestureDetector(
          onTap: () {
            if (isImage) {
              _openImage(context, fileUrl);
            } else {
              _openPdf(fileUrl);
            }
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: isImage
                      ? Image.network(
                          fileUrl,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 44,
                            height: 44,
                            color: const Color(0xFFF0F0F0),
                            child: const Icon(
                              Icons.broken_image,
                              color: Color(0xFF9E9E9E),
                              size: 22,
                            ),
                          ),
                        )
                      : Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isPdf ? Icons.picture_as_pdf : Icons.insert_drive_file,
                            color: Colors.red,
                            size: 26,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isImage
                            ? (getTranslated('image', context) ?? 'Image')
                            : (getTranslated('pdf', context) ?? 'PDF'),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF9E9E9E),
                        ),
                      ),
                      if (dateLabel.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          dateLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF9E9E9E),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Color(0xFFBDBDBD)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _worksSection(SellerModel user) {
    final files = user.file ?? [];
    if (files.isEmpty) {
      return Text(
        getTranslated('no_works_yet', context) ??
            'No work images uploaded yet.',
        style: const TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
      );
    }

    return SizedBox(
      height: 88,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: files.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final url = files[index];
          if (_isVideoUrl(url)) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: WorkVideoThumb(networkUrl: url),
            );
          }

          return GestureDetector(
            onTap: () => _openImage(context, url),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                url,
                width: 88,
                height: 88,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 88,
                  height: 88,
                  color: const Color(0xFFF0F0F0),
                  child: const Icon(Icons.broken_image),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatFullAddress(SellerModel user) {
    return [
      user.area,
      user.city,
      user.state,
      user.zipCode,
    ].where((e) => e != null && e.toString().trim().isNotEmpty).join(', ');
  }

  String _resolveCategoryLabel(SellerProvider provider, SellerModel user) {
    final categories = provider.sellerCategoryList;
    if (categories == null || categories.isEmpty) return 'Category';

    for (final category in categories) {
      if (category.id != user.sellerCategoryId) continue;
      return category.name ?? 'Category';
    }
    return 'Category';
  }

  double _averageRating(List<ManageServiceModel> services) {
    double total = 0;
    int count = 0;
    for (final service in services) {
      final ratings = service.rating;
      if (ratings == null || ratings.isEmpty) continue;
      for (final item in ratings) {
        final value = _ratingValueFrom(item);
        if (value != null && value > 0) {
          total += value;
          count++;
        }
      }
    }
    if (count == 0) return 0;
    return total / count;
  }

  double? _ratingValueFrom(dynamic item) {
    if (item == null) return null;
    if (item is num) return item.toDouble();
    if (item is Map) {
      final raw =
          item['average'] ?? item['avg'] ?? item['rating'] ?? item['value'];
      if (raw is num) return raw.toDouble();
      return double.tryParse(raw?.toString() ?? '');
    }
    return double.tryParse(item.toString());
  }

  void _openImage(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: InteractiveViewer(child: Image.network(url)),
        ),
      ),
    );
  }

  void _openPdf(String url) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PdfViewScreen(url: url)),
    );
  }
}

class _AddressMapPreview extends StatefulWidget {
  final String address;
  final VoidCallback? onExpand;

  const _AddressMapPreview({
    required this.address,
    this.onExpand,
  });

  @override
  State<_AddressMapPreview> createState() => _AddressMapPreviewState();
}

class _AddressMapPreviewState extends State<_AddressMapPreview> {
  static const Color _purple = Color(0xFF6236B8);
  LatLng? _position;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _resolveLocation();
  }

  @override
  void didUpdateWidget(covariant _AddressMapPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.address != widget.address) {
      _resolveLocation();
    }
  }

  Future<void> _resolveLocation() async {
    final address = widget.address.trim();
    if (address.isEmpty) {
      if (mounted) {
        setState(() {
          _position = null;
          _loading = false;
        });
      }
      return;
    }

    setState(() => _loading = true);
    try {
      final locations = await locationFromAddress(address);
      if (!mounted) return;
      if (locations.isNotEmpty) {
        setState(() {
          _position = LatLng(
            locations.first.latitude,
            locations.first.longitude,
          );
          _loading = false;
        });
      } else {
        setState(() {
          _position = null;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _position = null;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasAddress = widget.address.trim().isNotEmpty;

    return GestureDetector(
      onTap: widget.onExpand,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            SizedBox(
              height: 160,
              width: double.infinity,
              child: _buildMapBody(),
            ),
            if (hasAddress && widget.onExpand != null)
              Positioned(
                top: 10,
                right: 10,
                child: GestureDetector(
                  onTap: widget.onExpand,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.open_in_full, size: 16),
                  ),
                ),
              ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on,
                        size: 18, color: Color(0xFF1A1A1A)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        hasAddress ? widget.address : 'No address added',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF1A1A1A),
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
    );
  }

  Widget _buildMapBody() {
    if (_loading) {
      return Container(
        color: const Color(0xFFE8EDF2),
        child: const Center(
          child: CircularProgressIndicator(strokeWidth: 2, color: _purple),
        ),
      );
    }

    if (_position == null) {
      return Container(
        color: const Color(0xFFE8EDF2),
        child: const Center(
          child: Icon(Icons.map_outlined, size: 48, color: Color(0xFFB0BEC5)),
        ),
      );
    }

    return GoogleMap(
      mapType: MapType.normal,
      initialCameraPosition: CameraPosition(target: _position!, zoom: 15),
      markers: {
        Marker(
          markerId: const MarkerId('artist_address'),
          position: _position!,
        ),
      },
      zoomControlsEnabled: false,
      myLocationButtonEnabled: false,
      compassEnabled: false,
      mapToolbarEnabled: false,
      liteModeEnabled: true,
      onTap: (_) => widget.onExpand?.call(),
    );
  }
}
