import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/registration_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/widget/verify_otp_layout.dart';

class RegistrationOtpScreen extends StatefulWidget {
  final String phone;

  const RegistrationOtpScreen({Key? key, required this.phone})
      : super(key: key);

  @override
  State<RegistrationOtpScreen> createState() => _RegistrationOtpScreenState();
}

class _RegistrationOtpScreenState extends State<RegistrationOtpScreen> {
  Timer? _timer;
  int _secondsRemaining = 60;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    authProvider.updateRegistrationOtpCode('');
    _secondsRemaining = authProvider.registrationResendTime;
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    setState(() => _canResend = false);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 1) {
        setState(() => _secondsRemaining--);
      } else {
        timer.cancel();
        setState(() => _canResend = true);
      }
    });
  }

  void _restartTimer(int seconds) {
    setState(() => _secondsRemaining = seconds);
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        return VerifyOtpLayout(
          phone: widget.phone,
          otpCode: authProvider.registrationOtpCode,
          onOtpChanged: authProvider.updateRegistrationOtpCode,
          secondsRemaining: _secondsRemaining,
          canResend: _canResend,
          isVerifyEnabled: authProvider.isEnableRegistrationOtp,
          isLoading: authProvider.isRegistrationOtpLoading,
          onResend: authProvider.isRegistrationOtpLoading
              ? null
              : () {
                  authProvider.resendRegisterOtp(widget.phone).then((value) {
                    if (!mounted) return;
                    if (value.isSuccess) {
                      showCustomSnackBar(
                        value.message ??
                            getTranslated('otp_sent_successfully', context) ??
                            'OTP sent successfully.',
                        context,
                        isError: false,
                      );
                      _restartTimer(authProvider.registrationResendTime);
                    } else {
                      showCustomSnackBar(
                        value.message ??
                            getTranslated('something_went_wrong', context) ??
                            'Something went wrong',
                        context,
                      );
                    }
                  });
                },
          onVerify: () {
            final navigator = Navigator.of(context);
            authProvider.verifyRegisterPhone(widget.phone).then((value) {
              if (!mounted) return;
              if (value.isSuccess) {
                showCustomSnackBar(
                  value.message ??
                      getTranslated('phone_verified_successfully', context) ??
                      'Phone verified successfully.',
                  context,
                  isError: false,
                );
                navigator.pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (_) => const RegistrationScreen(),
                  ),
                  (route) => route.isFirst,
                );
              } else {
                showCustomSnackBar(
                  value.message ??
                      getTranslated('invalid_otp_try_again', context) ??
                      'Invalid OTP, please try again',
                  context,
                );
              }
            });
          },
        );
      },
    );
  }
}
