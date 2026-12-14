import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/booking_model.dart';
import 'package:sixvalley_vendor_app/helper/price_converter.dart';
import 'package:sixvalley_vendor_app/provider/order_provider.dart';
import 'package:sixvalley_vendor_app/view/base/booking_action_confirmation_dialog.dart';
import 'package:sixvalley_vendor_app/view/base/custom_image.dart';
import 'package:sixvalley_vendor_app/view/screens/Subcriptionplans/MyBookingDetails.dart';

class _StatusBadge {
  final String label;
  final Color color;

  const _StatusBadge({required this.label, required this.color});
}

class BookingListCardWidget extends StatelessWidget {
  final BookingData bookingModel;

  const BookingListCardWidget({Key? key, required this.bookingModel})
      : super(key: key);

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      return DateFormat('MMM dd, yyyy').format(DateTime.parse(dateStr));
    } catch (_) {
      return dateStr;
    }
  }

  String _customerName() {
    final user = bookingModel.user;
    if (user != null) {
      final name = '${user.fName ?? ''} ${user.lName ?? ''}'.trim();
      if (name.isNotEmpty) return name;
    }
    return bookingModel.patientName ?? 'Customer';
  }

  _StatusBadge _statusBadge(int? status) {
    switch (status) {
      case 1:
        return const _StatusBadge(
          label: 'ACCEPTED',
          color: Color(0xFFFF9800),
        );
      case 2:
        return const _StatusBadge(
          label: 'COMPLETED',
          color: Color(0xFF2E7D32),
        );
      case 4:
        return const _StatusBadge(
          label: 'CANCELLED',
          color: Color(0xFFD32F2F),
        );
      default:
        return const _StatusBadge(
          label: 'Pending',
          color: Color(0xFF2196F3),
        );
    }
  }

  void _openDetails(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingDetailsScreen(
          bookingData: bookingModel,
          status: bookingModel.status ?? 0,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final thumbnailUrl = bookingModel.service?.thumbnail != null
        ? '${bookingModel.service!.thumbnail}'
        : null;
    final badge = _statusBadge(bookingModel.status);
    final isPending = bookingModel.status == 0;

    return Consumer<OrderProvider>(
      builder: (context, order, _) {
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => _openDetails(context),
                behavior: HitTestBehavior.opaque,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0E8),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.all(2),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: thumbnailUrl != null
                            ? CustomImage(
                                image: thumbnailUrl,
                                width: 68,
                                height: 68,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                color: const Color(0xFFF0F0F0),
                                child: const Icon(
                                  Icons.image_outlined,
                                  color: Color(0xFFBDBDBD),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  '#BID-${bookingModel.bookingId ?? bookingModel.id}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF9E9E9E),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                bookingModel.displayBookingDateRange.isNotEmpty
                                    ? bookingModel.displayBookingDateRange
                                    : _formatDate(bookingModel.createdAt),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF9E9E9E),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  bookingModel.service?.name ?? 'Service',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1A1A1A),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: badge.color,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  badge.label,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(
                                Icons.person_outline,
                                size: 16,
                                color: Color(0xFF9E9E9E),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  _customerName(),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF9E9E9E),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          if ((bookingModel.paidAmount ?? 0) > 0)
                            Text(
                              PriceConverter.convertPrice(
                                context,
                                bookingModel.paidAmount ?? 0,
                              ),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF6236B8),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Accept/Reject for pending bookings — no subscription required
              if (isPending) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          showBookingActionConfirmation(
                            context: context,
                            isAccept: true,
                            onConfirm: () {
                              order.updateBookingStatus(
                                bookingModel.id,
                                '1',
                                context,
                                order.orderType,
                              );
                            },
                          );
                        },
                        child: Container(
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1B8724),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Accept',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          showBookingActionConfirmation(
                            context: context,
                            isAccept: false,
                            onConfirm: () {
                              order.updateBookingStatus(
                                bookingModel.id,
                                '4',
                                context,
                                order.orderType,
                              );
                            },
                          );
                        },
                        child: Container(
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color(0xFFD32F2F),
                            ),
                          ),
                          child: const Text(
                            'Reject',
                            style: TextStyle(
                              color: Color(0xFFD32F2F),
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
