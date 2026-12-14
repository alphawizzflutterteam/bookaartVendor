import 'dart:convert';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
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
import 'package:url_launcher/url_launcher.dart';

import '../../../provider/splash_provider.dart';
import '../../../utill/styles.dart';
import '../Service/RescheduleModel.dart';
import 'app_token_data.dart';

class BookingDetailsScreen extends StatefulWidget {
  final BookingData? bookingData;
  final int status;
  /// Booking primary id; used to load the booking when [bookingData] is not
  /// available (e.g. opened from a notification) and for pull-to-refresh.
  final int? bookingId;

  const BookingDetailsScreen(
      {Key? key, this.bookingData, this.status = 0, this.bookingId})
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

  BookingData? _booking;
  bool _isFetching = false;
  bool _fetchedOnce = false;

  String? bookingStatus;
  @override
  void initState() {
    super.initState();
    _booking = widget.bookingData;
    _setBookingStatus();
    if (_booking == null && widget.bookingId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _refreshBooking());
    }
  }

  void _setBookingStatus() {
    bookingStatus = _booking?.status == 0
        ? 'Pending'
        : _booking?.status == 1
            ? 'Confirm'
            : _booking?.status == 2
                ? 'Completed'
                : _booking?.status == 4
                    ? 'Cancelled'
                    : '';
  }

  /// Reloads this booking from the server (pull-to-refresh / notification).
  Future<void> _refreshBooking() async {
    final id = _booking?.id ?? widget.bookingId;
    if (id == null) return;
    setState(() => _isFetching = true);
    final fresh = await Provider.of<OrderProvider>(context, listen: false)
        .getBookingDetails(id);
    if (!mounted) return;
    setState(() {
      _isFetching = false;
      _fetchedOnce = true;
      if (fresh != null) {
        _booking = fresh;
        _setBookingStatus();
      }
    });
  }

  Future<void> _callCustomer(String phone) async {
    final number = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (number.isEmpty) return;
    final uri = Uri(scheme: 'tel', path: number);
    try {
      final launched =
          await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && mounted) {
        showCustomSnackBar('Unable to open the phone dialer', context);
      }
    } catch (_) {
      if (mounted) {
        showCustomSnackBar('Unable to open the phone dialer', context);
      }
    }
  }

  List<String> _serviceImages() {
    try {
      final raw = _booking?.service?.images;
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
    final raw = _booking?.createdAt;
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
    final dates = _booking?.bookingDates ?? [];
    final labels = dates
        .map(_formatSingleDate)
        .where((e) => e.isNotEmpty)
        .toList();
    if (labels.isNotEmpty) return labels;

    final raw = _booking?.bookingDatetime;
    if (raw == null || raw.trim().isEmpty) return [];
    return raw
        .split(RegExp(r'\s*[-–]\s*'))
        .map(_formatSingleDate)
        .where((e) => e.isNotEmpty)
        .toList();
  }

  String _formatTimeSlot() {
    final rawTime = _booking?.bookingTime?.trim() ?? '';
    final till = _booking?.tillTime?.trim() ?? '';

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
    final id = _booking?.bookingId ?? '-';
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
    final thumbnail = _booking?.service?.thumbnail;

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
    final serviceName = _booking?.service?.name ?? 'Service';
    final price =
        _booking?.paidAmount ?? _booking?.sellerAmount;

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
                child: _statusBadgeOverlay(_booking?.status ?? 0),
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
      body: _booking == null
          ? Center(
              child: _isFetching || (widget.bookingId != null && !_fetchedOnce)
                  ? const CircularProgressIndicator(color: _purple)
                  : const Text('Booking not found'),
            )
          : RefreshIndicator(
              color: _purple,
              onRefresh: _refreshBooking,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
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
                    customerReview(),
                    if (_booking?.status != 0) statusAndPayment(),
                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                  ],
                ),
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
    final user = _booking?.user;
    final name = '${user?.fName ?? ''} ${user?.lName ?? ''}'.trim();
    final phone = (user?.phone?.trim().isNotEmpty == true)
        ? user!.phone!.trim()
        : (_booking?.patientMobile?.trim() ?? '');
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
              if (phone.isNotEmpty) ...[
                const SizedBox(width: 8),
                Material(
                  color: const Color(0xFF1B8724),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => _callCustomer(phone),
                    child: const Padding(
                      padding: EdgeInsets.all(10),
                      child: Icon(Icons.call, color: Colors.white, size: 22),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// Customer's rating & review for this booking's service.
  Widget customerReview() {
    final review = _booking?.review;
    final rating = (review?.rating ?? 0).clamp(0, 5);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Customer Rating & Review', Icons.star_outline_rounded),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 18),
          padding: const EdgeInsets.all(16),
          decoration: _cardDecoration(),
          child: review == null
              ? Text(
                  'The customer has not rated this service yet.',
                  style: robotoRegular.copyWith(
                    fontSize: 13,
                    color: const Color(0xFF6B7280),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ...List.generate(
                          5,
                          (i) => Icon(
                            i < rating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 22,
                            color: const Color(0xFFFFB300),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$rating/5',
                          style: robotoMedium.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: _navyText,
                          ),
                        ),
                      ],
                    ),
                    if (review.comment?.trim().isNotEmpty == true) ...[
                      const SizedBox(height: 10),
                      Text(
                        review.comment!.trim(),
                        style: robotoRegular.copyWith(
                          fontSize: 14,
                          color: _navyText,
                          height: 1.4,
                        ),
                      ),
                    ],
                    if (review.attachment.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 64,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: review.attachment.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (_, i) => ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              review.attachment[i],
                              width: 64,
                              height: 64,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 64,
                                height: 64,
                                color: const Color(0xFFF5F5F5),
                                child: const Icon(Icons.broken_image_outlined,
                                    color: _labelGrey),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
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
        _booking?.sellerAmount ?? _booking?.paidAmount;
    final grandTotal =
        _booking?.paidAmount ?? _booking?.sellerAmount;
    final hasServiceFee = serviceFee != null && serviceFee > 0;
    final hasGrandTotal = grandTotal != null && grandTotal > 0;
    final hasPaymentMethod =
        _booking?.paymentMethod?.isNotEmpty == true;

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
                  _booking!.paymentMethod!,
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
                value: _booking?.patientName,
              ),
              _detailRow(
                icon: Icons.phone_android_outlined,
                label: 'Booking Mobile',
                value: _booking?.patientMobile,
              ),
              _detailRow(
                icon: Icons.mail_outline,
                label: 'Booking Email',
                value: _booking?.patientEmail,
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
                              _booking?.googleAddress?.isNotEmpty ==
                                      true
                                  ? _booking!.googleAddress!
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
                    _booking?.id,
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
        'service_id': _booking!.serviceId.toString(),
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
        showCustomSnackBar('Something went wrong', context, isError: true);
        return null;
      }
    } catch (error) {
      setState(() {
        isLoading = false;
      });
      showCustomSnackBar('Error: $error', context, isError: true);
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
                        id: _booking!.id.toString(),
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
        showCustomSnackBar('Reschedule Success', context, isError: false);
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
    showCustomSnackBar(message, context, isError: true);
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
