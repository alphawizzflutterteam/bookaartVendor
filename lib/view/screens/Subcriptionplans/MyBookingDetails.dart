import 'dart:convert';
import 'dart:ui' as ui;

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_vendor_app/data/model/response/booking_model.dart';
import 'package:sixvalley_vendor_app/provider/order_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/globles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/custom_divider.dart';
import 'package:sixvalley_vendor_app/widgets/app_dropdown.dart';

import '../../../provider/splash_provider.dart';
import '../../../utill/styles.dart';
import '../Service/RescheduleModel.dart';
import 'app_token_data.dart';

class BookingDetailsScreen extends StatefulWidget {
  final BookingData? bookingData;
  final int status;

  const BookingDetailsScreen(
      {Key? key, required this.bookingData, required this.status})
      : super(key: key);

  @override
  _BookingDetailsScreenState createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  static const Color _purple = Color(0xFF6236B8);
  static const Color _navyText = Color(0xFF1E2A4A);
  static const Color _pageBg = Color(0xFFF5F7FA);
  static const Color _labelGrey = Color(0xFF9E9E9E);

  bool _isLoading = false;

  String? bookingStatus;
  @override
  void initState() {
    super.initState();
    bookingStatus = widget.bookingData?.status == 0
        ? 'Pending'
        : widget.bookingData?.status == 1
            ? 'Confirm'
            : widget.bookingData?.status == 2
                ? 'Completed'
                : widget.bookingData?.status == 4
                    ? 'Cancelled'
                    : '';
  }

  List<String> _serviceImages() {
    try {
      final raw = widget.bookingData?.service?.images;
      if (raw == null || raw.isEmpty) return [];
      final decoded = json.decode(raw);
      if (decoded is List) {
        return List<String>.from(decoded);
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: _purple, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: robotoMedium.copyWith(
              fontSize: 16,
              color: _navyText,
            ),
          ),
        ],
      ),
    );
  }

  String _formatCreatedAt() {
    final raw = widget.bookingData?.createdAt;
    if (raw == null || raw.isEmpty) return '';
    try {
      return DateFormat('MMM dd, yyyy • HH:mm').format(DateTime.parse(raw));
    } catch (_) {
      return raw;
    }
  }

  String _formatSingleDate(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return '';
    try {
      final datePart = value.contains('T') ? value.split('T').first : value;
      return DateFormat('dd MMM yyyy').format(DateTime.parse(datePart));
    } catch (_) {
      try {
        return formatDate(value, format: 'dd MMM yyyy');
      } catch (_) {
        return value;
      }
    }
  }

  List<String> _bookingDateLabels() {
    final dates = widget.bookingData?.bookingDates ?? [];
    final labels = dates
        .map(_formatSingleDate)
        .where((e) => e.isNotEmpty)
        .toList();
    if (labels.isNotEmpty) return labels;

    final raw = widget.bookingData?.bookingDatetime;
    if (raw == null || raw.trim().isEmpty) return [];
    return raw
        .split(RegExp(r'\s*[-–]\s*'))
        .map(_formatSingleDate)
        .where((e) => e.isNotEmpty)
        .toList();
  }

  String _formatTimeSlot() {
    final rawTime = widget.bookingData?.bookingTime?.trim() ?? '';
    final till = widget.bookingData?.tillTime?.trim() ?? '';

    String? from;
    String? to;
    if (rawTime.contains('-')) {
      final parts = rawTime.split(RegExp(r'\s*-\s*'));
      if (parts.length >= 2) {
        from = parts.first.trim();
        to = parts.last.trim();
      }
    }
    from ??= rawTime;
    to ??= till;

    if (from.isEmpty && to.isEmpty) return '-';
    if (to.isEmpty) return _formatSlotTime(from);
    return '${_formatSlotTime(from)} – ${_formatSlotTime(to)}';
  }

  String _formatPrice(num? amount) {
    if (amount == null) return '₹0';
    return '₹${NumberFormat('#,##0', 'en_IN').format(amount)}';
  }

  Widget _buildBookingIdRow() {
    final id = widget.bookingData?.bookingId ?? '-';
    final displayId = id.toUpperCase().startsWith('BID') ? '#$id' : '#BID-$id';

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            displayId,
            style: robotoMedium.copyWith(
              fontSize: 14,
              color: _navyText,
            ),
          ),
          Text(
            _formatCreatedAt(),
            style: robotoRegular.copyWith(
              fontSize: 12,
              color: _labelGrey,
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
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: Theme.of(context).primaryColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: robotoMedium.copyWith(
                  fontSize: 16,
                  color: _navyText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _detailRow({
    required IconData icon,
    required String label,
    required String? value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: _purple),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: robotoRegular.copyWith(
                fontSize: 13,
                color: ColorResources.textColor,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              (value == null || value.isEmpty) ? 'N/A' : value,
              textAlign: TextAlign.end,
              style: robotoMedium.copyWith(
                fontSize: 13,
                color: valueColor ?? _navyText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadgeOverlay(int status) {
    final text = getStatusText(status);
    final color = getStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: robotoMedium.copyWith(
          fontSize: 12,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildServiceImage({double height = 190}) {
    final images = _serviceImages();
    final splash = Provider.of<SplashProvider>(context, listen: false);
    final baseUrl = splash.baseUrls?.productImageUrl ?? '';
    final thumbnail = widget.bookingData?.service?.thumbnail;

    if (images.isEmpty && (thumbnail == null || thumbnail.isEmpty)) {
      return Container(
        height: height,
        width: double.infinity,
        color: Colors.grey.shade200,
        child: Icon(
          Icons.image_outlined,
          size: 48,
          color: Colors.grey.shade400,
        ),
      );
    }

    final displayImages = images.isNotEmpty ? images : [thumbnail!];

    if (displayImages.length == 1) {
      return _fullVisibleImage('$baseUrl/${displayImages.first}', height);
    }

    return CarouselSlider(
      options: CarouselOptions(
        height: height,
        autoPlay: true,
        enlargeCenterPage: false,
        viewportFraction: 1,
      ),
      items: displayImages
          .map((url) => _fullVisibleImage('$baseUrl/$url', height))
          .toList(),
    );
  }

  /// Shows the whole image (no crop): blurred cover fill behind a contained image.
  Widget _fullVisibleImage(String url, double height) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                Container(color: Colors.grey.shade200),
          ),
          ClipRect(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(color: Colors.black.withOpacity(0.15)),
            ),
          ),
          Image.network(
            url,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Container(
              color: Colors.grey.shade200,
              child: Icon(Icons.broken_image, color: Colors.grey.shade400),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceOverviewCard() {
    final serviceName = widget.bookingData?.service?.name ?? 'Service';
    final price =
        widget.bookingData?.paidAmount ?? widget.bookingData?.sellerAmount;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      decoration: _cardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              _buildServiceImage(),
              Positioned(
                top: 12,
                right: 12,
                child: _statusBadgeOverlay(widget.bookingData?.status ?? 0),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  serviceName,
                  style: robotoMedium.copyWith(
                    fontSize: 18,
                    color: _navyText,
                  ),
                ),
                if (price != null && price > 0) ...[
                  const SizedBox(height: 6),
                  Text(
                    _formatPrice(price),
                    style: robotoMedium.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: _purple,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBg,
      appBar: CustomAppBar(
        title: 'Booking Details',
        isBackButtonExist: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBookingIdRow(),
            _buildServiceOverviewCard(),
            bookingDetail(),
            customerDetail(),
            paymentBreakdown(),
            summary(),
            if (widget.bookingData?.status != 0) statusAndPayment(),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoColumn({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: robotoRegular.copyWith(
            fontSize: 11,
            color: _labelGrey,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Icon(icon, size: 18, color: _purple),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                value,
                style: robotoMedium.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _navyText,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatSlotTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '-';
    final value = raw.trim();
    for (final pattern in ['HH:mm:ss', 'HH:mm', 'hh:mm a', 'h:mm a']) {
      try {
        final parsed = DateFormat(pattern).parseStrict(value);
        return DateFormat(parsed.minute == 0 ? 'h a' : 'h:mm a')
            .format(parsed);
      } catch (_) {}
    }
    return value;
  }

  Widget bookingDetail() {
    final dates = _bookingDateLabels();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Booking Details', Icons.calendar_today_outlined),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 18),
          padding: const EdgeInsets.all(16),
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DATE',
                style: robotoRegular.copyWith(
                  fontSize: 11,
                  color: _labelGrey,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 10),
              if (dates.isEmpty)
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined,
                        size: 18, color: _purple),
                    const SizedBox(width: 8),
                    Text(
                      'N/A',
                      style: robotoMedium.copyWith(
                        fontSize: 15,
                        color: _navyText,
                      ),
                    ),
                  ],
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: dates
                      .map(
                        (date) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: _purple.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _purple.withOpacity(0.22),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.calendar_today_outlined,
                                  size: 13, color: _purple),
                              const SizedBox(width: 6),
                              Text(
                                date,
                                style: robotoMedium.copyWith(
                                  fontSize: 13,
                                  color: _navyText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              const SizedBox(height: 16),
              _infoColumn(
                label: 'TIME SLOT',
                value: _formatTimeSlot(),
                icon: Icons.access_time_rounded,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _customerAvatar(User? user, String name) {
    final splash = Provider.of<SplashProvider>(context, listen: false);
    final baseUrl = splash.baseUrls?.customerImageUrl ?? '';
    final hasImage = user?.image?.isNotEmpty == true;

    Widget fallback = Container(
      color: const Color(0xFFF5F5F5),
      alignment: Alignment.center,
      child: name.isNotEmpty
          ? Text(
              name[0].toUpperCase(),
              style: robotoMedium.copyWith(fontSize: 22, color: _purple),
            )
          : Icon(Icons.face_outlined, size: 30, color: Colors.grey.shade500),
    );

    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFF0C9A8), width: 1.5),
      ),
      padding: const EdgeInsets.all(2),
      child: ClipOval(
        child: hasImage
            ? Image.network(
                '$baseUrl/${user!.image}',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => fallback,
              )
            : fallback,
      ),
    );
  }

  Widget customerDetail() {
    final user = widget.bookingData?.user;
    final name = '${user?.fName ?? ''} ${user?.lName ?? ''}'.trim();
    final phone = user?.phone ?? '';
    final displayPhone =
        phone.isEmpty ? '' : (phone.startsWith('+') ? phone : '+91 $phone');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Customer Details', Icons.person_outline),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 18),
          padding: const EdgeInsets.all(16),
          decoration: _cardDecoration(),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _customerAvatar(user, name),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? 'N/A' : name,
                      style: robotoMedium.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _navyText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (displayPhone.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            Icon(Icons.phone_outlined,
                                size: 15, color: _labelGrey),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                displayPhone,
                                style: robotoRegular.copyWith(
                                  fontSize: 13,
                                  color: const Color(0xFF6B7280),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (user?.email?.isNotEmpty == true)
                      Row(
                        children: [
                          Icon(Icons.mail_outline,
                              size: 15, color: _labelGrey),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              user!.email!,
                              style: robotoRegular.copyWith(
                                fontSize: 13,
                                color: const Color(0xFF6B7280),
                              ),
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
      ],
    );
  }

  Widget _paymentRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: robotoRegular.copyWith(
              fontSize: 14,
              color: isBold ? _labelGrey : ColorResources.textColor,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
              letterSpacing: isBold ? 0.5 : 0,
            ),
          ),
          Text(
            value,
            style: robotoMedium.copyWith(
              fontSize: isBold ? 20 : 14,
              color: isBold ? _purple : _navyText,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget paymentBreakdown() {
    final serviceFee =
        widget.bookingData?.sellerAmount ?? widget.bookingData?.paidAmount;
    final grandTotal =
        widget.bookingData?.paidAmount ?? widget.bookingData?.sellerAmount;
    final hasServiceFee = serviceFee != null && serviceFee > 0;
    final hasGrandTotal = grandTotal != null && grandTotal > 0;
    final hasPaymentMethod =
        widget.bookingData?.paymentMethod?.isNotEmpty == true;

    if (!hasServiceFee && !hasGrandTotal && !hasPaymentMethod) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Payment Breakdown', Icons.payments_outlined),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 18),
          padding: const EdgeInsets.all(16),
          decoration: _cardDecoration(),
          child: Column(
            children: [
              if (hasServiceFee)
                _paymentRow('Service Fee', _formatPrice(serviceFee)),
              if (hasServiceFee && hasGrandTotal) ...[
                const SizedBox(height: 8),
                const CustomDivider(height: 1, color: Color(0xFFE0E0E0)),
                const SizedBox(height: 8),
              ],
              if (hasGrandTotal)
                _paymentRow(
                  'GRAND TOTAL',
                  _formatPrice(grandTotal),
                  isBold: true,
                ),
              if (hasPaymentMethod) ...[
                if (hasServiceFee || hasGrandTotal) const SizedBox(height: 8),
                _paymentRow(
                  'Payment Method',
                  widget.bookingData!.paymentMethod!,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget summary() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Booking Summary', Icons.summarize_outlined),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 18),
          padding: const EdgeInsets.all(16),
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow(
                icon: Icons.badge_outlined,
                label: 'Booking Name',
                value: widget.bookingData?.patientName,
              ),
              _detailRow(
                icon: Icons.phone_android_outlined,
                label: 'Booking Mobile',
                value: widget.bookingData?.patientMobile,
              ),
              _detailRow(
                icon: Icons.mail_outline,
                label: 'Booking Email',
                value: widget.bookingData?.patientEmail,
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: _purple,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Address',
                            style: robotoRegular.copyWith(
                              fontSize: 13,
                              color: ColorResources.textColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _purple.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: _purple.withOpacity(0.15),
                              ),
                            ),
                            child: Text(
                              widget.bookingData?.googleAddress?.isNotEmpty ==
                                      true
                                  ? widget.bookingData!.googleAddress!
                                  : 'N/A',
                              style: robotoRegular.copyWith(
                                fontSize: 13,
                                color: _navyText,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  bool get _isStatusLocked =>
      bookingStatus == 'Completed' || bookingStatus == 'Cancelled';

  Widget statusAndPayment() {
    return Consumer<OrderProvider>(
      builder: (context, provider, child) {
        if (_isStatusLocked) {
          final isCompleted = bookingStatus == 'Completed';
          final color = isCompleted
              ? const Color(0xFF2E7D32)
              : const Color(0xFFC62828);
          return _sectionCard(
            title: 'Booking Status',
            icon: Icons.sync_alt_outlined,
            children: [
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: color.withOpacity(0.35)),
                ),
                child: Row(
                  children: [
                    Icon(
                      isCompleted ? Icons.check_circle : Icons.cancel,
                      size: 18,
                      color: color,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      bookingStatus ?? '',
                      style: robotoMedium.copyWith(
                        fontSize: 14,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'This booking is ${bookingStatus?.toLowerCase()}. Status can no longer be changed.',
                style: robotoRegular.copyWith(
                  fontSize: 12,
                  color: _labelGrey,
                ),
              ),
            ],
          );
        }

        return _sectionCard(
          title: 'Update Status',
          icon: Icons.sync_alt_outlined,
          children: [
            Text(
              'Booking Status',
              style: robotoRegular.copyWith(
                fontSize: 13,
                color: ColorResources.textColor,
              ),
            ),
            const SizedBox(height: 8),
            AppDropdown<String>(
              margin: EdgeInsets.zero,
              items: const [
                'Pending',
                'Confirm',
                'Completed',
                // 'Re-scheduled',
                'Cancelled',
              ],
              value: bookingStatus,
              onChanged: (value) {
                if (value != null && value != bookingStatus) {
                  final status = value == 'Pending'
                      ? '0'
                      : value == 'Confirm'
                          ? '1'
                          : value == 'Completed'
                              ? '2'
                              : value == 'Cancelled'
                                  ? '4'
                                  : '3';
                  provider.updateBookingStatus(
                    widget.bookingData?.id,
                    status,
                    context,
                    provider.orderType,
                  );
                  setState(() {
                    bookingStatus = value;
                  });
                }
              },
            ),
          ],
        );
      },
    );
  }

  String getStatusText(int status) {
    switch (status) {
      case 0:
        return "Pending";
      case 1:
        return "Confirm";
      case 2:
        return "Completed";
      case 3:
        return "Re-scheduled";
      case 4:
        return "Cancelled";
      default:
        return "Pending";
    }
  }

  Color getStatusColor(int status) {
    switch (status) {
      case 0:
        return const Color(0xFFFF9800);
      case 1:
        return const Color(0xFFF57C00);
      case 2:
        return const Color(0xFF2E7D32);
      case 3:
        return const Color(0xFF7B1FA2);
      case 4:
        return const Color(0xFFC62828);
      default:
        return const Color(0xFFFF9800);
    }
  }

  DateTime? selectedDate;
  List<String> timeSlots = [];
  String? selectedTimeSlot;
  bool isLoading = false;

  Future<RescheduleModel?> fetchTimeSlots(DateTime date) async {
    setState(() {
      isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.token) ?? "";
      final formattedDate = DateFormat('yyyy-MM-dd').format(date);
      var headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
          '${AppConstants.baseUrl}/api/v3/seller/services/get_timeslots',
        ),
      );
      request.fields.addAll({
        'service_id': widget.bookingData!.serviceId.toString(),
        'date': formattedDate,
      });

      request.headers.addAll(headers);
      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        var result = await response.stream.bytesToString();
        print(result);
        final rescheduleModel = RescheduleModel.fromJson(json.decode(result));

        showDialog(
          context: context,
          builder: (context) {
            return timeSlotListPopup(rescheduleModel);
          },
        );
        setState(() {
          isLoading = false;
        });
        print("Success: ${rescheduleModel.toString()}");
        return rescheduleModel;
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Something went wrong')));
        return null;
      }
    } catch (error) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $error')));
      return null;
    }
  }

  void showDatePickerPopup() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (pickedDate != null && pickedDate != selectedDate) {
      setState(() {
        selectedDate = pickedDate;
        selectedTimeSlot = null;
        timeSlots = [];
      });

      await fetchTimeSlots(pickedDate);
    }
  }

  Widget timeSlotListPopup(RescheduleModel? rescheduleModel) {
    if (rescheduleModel == null || rescheduleModel.data.isEmpty) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title:
            Text('No Time Slots', style: robotoMedium.copyWith(fontSize: 16)),
        content: Text(
          'No time slots available for selected date.',
          style: robotoRegular.copyWith(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      );
    }

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        'Select Time Slot',
        style: robotoMedium.copyWith(fontSize: 16, color: _navyText),
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: MediaQuery.of(context).size.height * 0.4,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView.separated(
                itemCount: rescheduleModel.data.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final slot = rescheduleModel.data[index];
                  return InkWell(
                    onTap: () {
                      _rescheduleBooking(
                        bookingdate: selectedDate ?? DateTime.now(),
                        id: widget.bookingData!.id.toString(),
                        slotid: slot.slotId.toString(),
                      );
                      Navigator.pop(context);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              Theme.of(context).primaryColor.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 18,
                            color: Theme.of(context).primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${slot.fromTime ?? '-'} - ${slot.toTime ?? '-'}',
                            style: robotoMedium.copyWith(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Future<void> _rescheduleBooking({
    required DateTime bookingdate,
    required String slotid,
    required String id,
  }) async {
    setState(() => _isLoading = true);

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString(AppConstants.token) ?? "";
      final formattedDate = DateFormat('yyyy-MM-dd').format(bookingdate);
      var headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
          '${AppConstants.baseUrl}/api/v3/seller/services/reschedule_service',
        ),
      );

      request.fields.addAll({
        'booking_date': formattedDate,
        'slot_id': slotid,
        'booking_id': id,
      });

      request.headers.addAll(headers);

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        var result = await response.stream.bytesToString();
        print("Reschedule Success: $result");
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Reschedule Success')));
      } else {
        var errorMessage = await response.stream.bytesToString();
        print("Error: $errorMessage");
        _showError(
            "Failed to reschedule booking. Error: ${response.reasonPhrase}");
      }
    } catch (e) {
      print("Exception: $e");
      _showError("An error occurred: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateBookingStatus(
      {required String status, String? id}) async {
    setState(() => _isLoading = true);

    try {
      var userId = await MyToken.getUserID();
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString(AppConstants.token) ?? "";

      var headers = {'Authorization': 'Bearer $token'};
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
          '${AppConstants.baseUrl}/api/v3/seller/services/update_booking_status',
        ),
      );
      request.fields.addAll({'booking_id': id ?? '', 'status': status});
      request.headers.addAll(headers);

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        var reslut = await response.stream.bytesToString();
        print(reslut);
        Navigator.pop(context);
      } else {
        _showError("Failed to update booking status.");
      }
    } catch (e) {
      _showError("An error occurred: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class DetailRow extends StatelessWidget {
  final String label;
  final String? value;
  final Color? valueColor;
  final bool isRequired;

  const DetailRow({
    Key? key,
    required this.label,
    required this.value,
    this.valueColor,
    required this.isRequired,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: isRequired ? Border.all(color: Colors.grey) : null,
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              '$label: ',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 5,
            child: Text(
              value ?? 'N/A',
              style: TextStyle(
                color: valueColor ?? Colors.black,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
