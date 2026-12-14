import 'package:flutter/material.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/manage_service_model.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/widgets/service_card_widget.dart';

class ServiceDetailsScreen extends StatelessWidget {
  static const Color _purple = Color(0xFF6236B8);

  final ManageServiceModel service;

  const ServiceDetailsScreen({Key? key, required this.service})
      : super(key: key);

  String _plainTextFromHtml(String? html) {
    if (html == null || html.trim().isEmpty) return '';
    return html_parser.parse(html).body?.text.trim() ?? '';
  }

  String _formatPrice(int? price) {
    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    ).format(price ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    final imageUrls =
        ServiceCardWidget.imageUrlCandidates(context, service);
    final description = _plainTextFromHtml(service.details);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        title: getTranslated('service_details', context) ?? 'Service Details',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: imageUrls.isNotEmpty
                    ? Image.network(
                        imageUrls.first,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) {
                          if (imageUrls.length > 1) {
                            return Image.network(
                              imageUrls[1],
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _placeholder(),
                            );
                          }
                          return _placeholder();
                        },
                      )
                    : _placeholder(),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(
                    service.name ?? 'Service',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: service.status == 1
                        ? const Color(0xFFE8F5E9)
                        : const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    service.status == 1 ? 'ACTIVE' : 'INACTIVE',
                    style: TextStyle(
                      color: service.status == 1
                          ? const Color(0xFF2E7D32)
                          : const Color(0xFF757575),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _formatPrice(service.unitPrice),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: _purple,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              getTranslated('description', context) ?? 'Description',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              description.isEmpty
                  ? (getTranslated('no_description', context) ??
                      'No description available')
                  : description,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF616161),
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFF0F0F0),
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_outlined,
        size: 48,
        color: Color(0xFFBDBDBD),
      ),
    );
  }
}
