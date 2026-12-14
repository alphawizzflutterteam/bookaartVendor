import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/api_response.dart';
import 'package:sixvalley_vendor_app/main.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/auth_screen.dart';

class ApiChecker {
  static DateTime? _lastRateLimitSnackAt;

  static bool _isRateLimited(ApiResponse apiResponse) {
    final error = apiResponse.error?.toString() ?? '';
    return error.contains('429') ||
        error.toLowerCase().contains('too many requests');
  }

  static void checkApi(ApiResponse apiResponse, {bool silent = false}) {
    if (apiResponse.error.toString() ==
        'Failed to load data - status code: 401') {
      Provider.of<AuthProvider>(Get.context!, listen: false).clearSharedData();
      Navigator.of(Get.context!).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const AuthScreen()),
          (route) => false);
      return;
    }

    String? errorMessage;
    if (apiResponse.error is String) {
      errorMessage = apiResponse.error.toString();
    } else {
      try {
        errorMessage = apiResponse.error.errors[0].message;
      } catch (_) {
        errorMessage = apiResponse.error.toString();
      }
    }

    if (kDebugMode) {
      print(errorMessage);
    }

    // Silent callers (background poll) never show snackbars.
    if (silent) return;

    // Avoid spamming snackbars for rate-limit (429) responses.
    if (_isRateLimited(apiResponse)) {
      final now = DateTime.now();
      if (_lastRateLimitSnackAt == null ||
          now.difference(_lastRateLimitSnackAt!).inSeconds > 20) {
        _lastRateLimitSnackAt = now;
        showCustomSnackBar(
          'Too many requests. Please wait a moment.',
          Get.context!,
        );
      }
      return;
    }

    showCustomSnackBar(errorMessage, Get.context!);
  }
}