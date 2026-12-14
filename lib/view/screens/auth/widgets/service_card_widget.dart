import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/manage_service_model.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/shop_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/AddService.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/service_details_screen.dart';

class ServiceCardWidget extends StatelessWidget {
  static const Color _purple = Color(0xFF6236B8);

  const ServiceCardWidget({Key? key, required this.service}) : super(key: key);
  final ManageServiceModel? service;

  String _formatPrice(int? price) {
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );
    return formatter.format(price ?? 0);
  }

  double _averageRating() {
    final ratings = service?.rating;
    if (ratings == null || ratings.isEmpty) return 0;

    final values = <double>[];
    for (final item in ratings) {
      final value = _ratingValueFrom(item);
      if (value != null && value > 0) {
        values.add(value);
      }
    }
    if (values.isEmpty) return 0;
    return values.reduce((a, b) => a + b) / values.length;
  }

  double? _ratingValueFrom(dynamic item) {
    if (item == null) return null;
    if (item is num) return item.toDouble();
    if (item is Map) {
      final raw = item['average'] ??
          item['avg'] ??
          item['rating'] ??
          item['value'];
      if (raw is num) return raw.toDouble();
      return double.tryParse(raw?.toString() ?? '');
    }
    return double.tryParse(item.toString());
  }

  static String? firstImageName(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final value = raw.trim();
    try {
      final decoded = json.decode(value);
      if (decoded is List && decoded.isNotEmpty) {
        final first = decoded.first.toString().trim();
        return first.isEmpty ? null : first;
      }
      if (decoded is String && decoded.trim().isNotEmpty) {
        return decoded.trim();
      }
    } catch (_) {
      return value;
    }
    return null;
  }

  static List<String> imageUrlCandidates(
    BuildContext context,
    ManageServiceModel item,
  ) {
    final baseUrls =
        Provider.of<SplashProvider>(context, listen: false).baseUrls;
    if (baseUrls == null) return [];

    final candidates = <String>[];
    void addPath(String? base, String file) {
      if (base == null || base.isEmpty || file.isEmpty) return;
      final normalizedBase =
          base.endsWith('/') ? base.substring(0, base.length - 1) : base;
      final normalizedFile =
          file.startsWith('/') ? file.substring(1) : file;
      candidates.add('$normalizedBase/$normalizedFile');
    }

    void addFile(String? file) {
      if (file == null || file.trim().isEmpty) return;
      final value = file.trim();
      if (value.startsWith('http://') || value.startsWith('https://')) {
        candidates.add(value);
        return;
      }
      addPath(baseUrls.productThumbnailUrl, value);
      addPath(baseUrls.productImageUrl, value);
    }

    addFile(item.thumbnail);
    addFile(firstImageName(item.images));

    return candidates.toSet().toList();
  }

  void _openView(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ServiceDetailsScreen(service: service!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = service!;
    final isActive = item.status == 1;
    final imageCandidates = imageUrlCandidates(context, item);
    final rating = _averageRating();
    return Align(
      alignment: Alignment.topCenter,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => _openView(context),
              child: Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 1.45,
                    child: imageCandidates.isNotEmpty
                        ? _FallbackNetworkImage(urls: imageCandidates)
                        : _imagePlaceholder(),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isActive
                            ? const Color(0xFF2E7D32)
                            : const Color(0xFF9E9E9E),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isActive ? 'ACTIVE' : 'INACTIVE',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name ?? 'Service',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A),
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _formatPrice(item.unitPrice),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.star,
                        size: 13,
                        color: Color(0xFFFF9800),
                      ),
                      const SizedBox(width: 2),
                      Text(
                        rating > 0 ? rating.toStringAsFixed(1) : '0',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF9E9E9E),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _ActionButton(
                          label: getTranslated('view', context) ?? 'VIEW',
                          color: const Color(0xFF455A64),
                          onTap: () => _openView(context),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _ActionButton(
                          label: getTranslated('edit', context) ?? 'EDIT',
                          color: _purple,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    AddServices(service: item),
                              ),
                            ).then((_) {
                              Provider.of<SellerProvider>(context,
                                      listen: false)
                                  .getService();
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _ActionButton(
                          label: getTranslated('delete', context) ?? 'DELETE',
                          color: const Color(0xFFD32F2F),
                          onTap: () => _confirmDelete(context, item.id),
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
    );
  }

  Future<void> _confirmDelete(BuildContext context, int? id) async {
    await showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                getTranslated('are_you_sure', context) ?? 'Are You Sure?',
                textAlign: TextAlign.center,
                style: robotoMedium.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                getTranslated('are_you_sure_want_to_delete_this_product',
                        context) ??
                    'Are you sure you want to delete?',
                textAlign: TextAlign.center,
                style: robotoRegular.copyWith(
                  fontSize: 14,
                  color: const Color(0xFF4A4A4A),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE0E0E0)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          getTranslated('cancel', context) ?? 'Cancel',
                          style: robotoMedium.copyWith(
                            fontSize: 15,
                            color: const Color(0xFF4A4A4A),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(dialogContext).pop();
                          Provider.of<SellerProvider>(context, listen: false)
                              .deleteService(context, id);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD32F2F),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          getTranslated('delete', context) ?? 'Delete',
                          style: robotoMedium.copyWith(
                            fontSize: 15,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFFF0F0F0),
      alignment: Alignment.center,
      child: Image.asset(
        Images.placeholderImage,
        width: 40,
        height: 40,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Icon(
          Icons.image_outlined,
          color: Color(0xFFBDBDBD),
          size: 32,
        ),
      ),
    );
  }
}

class _FallbackNetworkImage extends StatefulWidget {
  final List<String> urls;

  const _FallbackNetworkImage({required this.urls});

  @override
  State<_FallbackNetworkImage> createState() => _FallbackNetworkImageState();
}

class _FallbackNetworkImageState extends State<_FallbackNetworkImage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    if (_index >= widget.urls.length) {
      return Container(
        color: const Color(0xFFF0F0F0),
        alignment: Alignment.center,
        child: const Icon(
          Icons.image_outlined,
          color: Color(0xFFBDBDBD),
          size: 32,
        ),
      );
    }

    return Image.network(
      widget.urls[_index],
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: const Color(0xFFF0F0F0),
          alignment: Alignment.center,
          child: const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (_, __, ___) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (_index < widget.urls.length - 1) {
            setState(() => _index += 1);
          }
        });
        if (_index >= widget.urls.length - 1) {
          return Container(
            color: const Color(0xFFF0F0F0),
            alignment: Alignment.center,
            child: const Icon(
              Icons.image_outlined,
              color: Color(0xFFBDBDBD),
              size: 32,
            ),
          );
        }
        return Container(color: const Color(0xFFF0F0F0));
      },
    );
  }

  @override
  void didUpdateWidget(covariant _FallbackNetworkImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.urls.join('|') != widget.urls.join('|')) {
      _index = 0;
    }
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color, width: 1.2),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}
