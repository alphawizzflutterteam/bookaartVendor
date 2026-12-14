import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Consistent time pick/format helpers.
///
/// Fixes common bugs where dial clock selection drifts due to locale /
/// AM-PM / text-scale differences, and where `TimeOfDay.format(context)`
/// produces locale strings that later fail to parse.
class AppTimeHelper {
  static const Locale _pickerLocale = Locale('en', 'US');

  /// Show a stable time picker (English locale, fixed text scale).
  static Future<TimeOfDay?> showPicker({
    required BuildContext context,
    required TimeOfDay initialTime,
  }) {
    return showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: initialTime.hour.clamp(0, 23),
        minute: initialTime.minute.clamp(0, 59),
      ),
      initialEntryMode: TimePickerEntryMode.dial,
      builder: (context, child) {
        return Localizations.override(
          context: context,
          locale: _pickerLocale,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              alwaysUse24HourFormat: false,
              textScaler: TextScaler.noScaling,
            ),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }

  /// Always format in English `hh:mm a` (e.g. 03:30 PM).
  static String format(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour.clamp(0, 23),
      time.minute.clamp(0, 59),
    );
    return DateFormat('hh:mm a', 'en').format(dt);
  }

  /// Parse common time strings returned by API / pickers.
  static TimeOfDay? parse(String? value) {
    if (value == null) return null;
    final raw = value.trim();
    if (raw.isEmpty) return null;

    final patterns = <String>[
      'hh:mm a',
      'h:mm a',
      'HH:mm',
      'H:mm',
      'hh:mm:ss a',
      'HH:mm:ss',
    ];

    for (final pattern in patterns) {
      try {
        final parsed = DateFormat(pattern, 'en').parse(raw);
        return TimeOfDay(hour: parsed.hour, minute: parsed.minute);
      } catch (_) {}
    }

    // Fallback: "3:30 PM" / "15:30"
    try {
      final cleaned = raw.toUpperCase().replaceAll('.', '');
      final isPm = cleaned.contains('PM');
      final isAm = cleaned.contains('AM');
      final numeric = cleaned
          .replaceAll('AM', '')
          .replaceAll('PM', '')
          .trim();
      final parts = numeric.split(':');
      if (parts.length >= 2) {
        var hour = int.parse(parts[0].trim());
        final minute =
            int.parse(parts[1].replaceAll(RegExp(r'[^0-9]'), '').trim());
        if (isPm && hour < 12) hour += 12;
        if (isAm && hour == 12) hour = 0;
        return TimeOfDay(hour: hour.clamp(0, 23), minute: minute.clamp(0, 59));
      }
    } catch (_) {}

    return null;
  }

  static TimeOfDay addHours(TimeOfDay time, int hours) {
    final total = (time.hour + hours) % 24;
    return TimeOfDay(hour: total < 0 ? total + 24 : total, minute: time.minute);
  }
}
