import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

Future<void> showBookingActionConfirmation({
  required BuildContext context,
  required bool isAccept,
  required VoidCallback onConfirm,
}) {
  return showDialog(
    context: context,
    builder: (context) => BookingActionConfirmationDialog(
      isAccept: isAccept,
      onConfirm: onConfirm,
    ),
  );
}

class BookingActionConfirmationDialog extends StatelessWidget {
  static const Color _purple = Color(0xFF6236B8);

  final bool isAccept;
  final VoidCallback onConfirm;

  const BookingActionConfirmationDialog({
    Key? key,
    required this.isAccept,
    required this.onConfirm,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final title = isAccept
        ? (getTranslated('accept_order', context) ?? 'Accept Order?')
        : (getTranslated('reject_order', context) ?? 'Reject Order?');
    final message = isAccept
        ? (getTranslated('accept_order_message', context) ??
            'Are you sure you want to accept this order?')
        : (getTranslated('reject_order_message', context) ??
            'Are you sure you want to reject this order?');
    final confirmLabel = isAccept
        ? (getTranslated('yes_accept', context) ?? 'Yes, Accept')
        : (getTranslated('yes_reject', context) ?? 'Yes, Reject');

    return Dialog(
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
              title,
              textAlign: TextAlign.center,
              style: robotoMedium.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              message,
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
                      onPressed: () => Navigator.of(context).pop(),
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
                        Navigator.of(context).pop();
                        onConfirm();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _purple,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        confirmLabel,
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
    );
  }
}
