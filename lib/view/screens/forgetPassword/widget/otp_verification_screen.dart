import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/widget/verify_otp_layout.dart';
import 'package:sixvalley_vendor_app/view/screens/forgetPassword/widget/reset_password_widget.dart';

class VerificationScreen extends StatefulWidget {
  final String mobileNumber;

  const VerificationScreen(this.mobileNumber, {Key? key}) : super(key: key);

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  static const int _otpLength = 6;

  Timer? _timer;
  int _secondsRemaining = 60;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    Provider.of<AuthProvider>(context, listen: false).updateVerificationCode('');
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

  void _restartTimer() {
    setState(() => _secondsRemaining = 60);
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        return VerifyOtpLayout(
          phone: widget.mobileNumber,
          otpLength: _otpLength,
          otpCode: authProvider.verificationCode,
          onOtpChanged: authProvider.updateVerificationCode,
          secondsRemaining: _secondsRemaining,
          canResend: _canResend,
          isVerifyEnabled: authProvider.isEnableVerificationCode,
          isLoading: authProvider.isPhoneNumberVerificationButtonLoading,
          onResend: () {
            authProvider.forgetPassword(widget.mobileNumber).then((value) {
              if (!mounted) return;
              if (value.isSuccess) {
                showCustomSnackBar('OTP sent successfully', context,
                    isError: false);
                _restartTimer();
              } else {
                showCustomSnackBar(value.message ?? 'Something went wrong',
                    context);
              }
            });
          },
          onVerify: () {
            final phoneVerification = Provider.of<SplashProvider>(context,
                        listen: false)
                    .configModel
                    ?.forgetPasswordVerification ==
                'phone';
            if (!phoneVerification) return;

            authProvider.verifyOtp(widget.mobileNumber).then((value) {
              if (!mounted) return;
              if (value.isSuccess) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ResetPasswordWidget(
                      mobileNumber: widget.mobileNumber,
                      otp: authProvider.verificationCode,
                    ),
                  ),
                  (route) => false,
                );
              } else {
                showCustomSnackBar(
                  value.message ?? 'Invalid OTP, please try again',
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
