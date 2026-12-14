import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';

class VerifyOtpLayout extends StatelessWidget {
  static const Color purple = Color(0xFF6236B8);

  final String phone;
  final int otpLength;
  final String otpCode;
  final ValueChanged<String> onOtpChanged;
  final int secondsRemaining;
  final bool canResend;
  final bool isVerifyEnabled;
  final bool isLoading;
  final VoidCallback onVerify;
  final VoidCallback? onResend;

  const VerifyOtpLayout({
    Key? key,
    required this.phone,
    this.otpLength = 6,
    required this.otpCode,
    required this.onOtpChanged,
    required this.secondsRemaining,
    required this.canResend,
    required this.isVerifyEnabled,
    required this.isLoading,
    required this.onVerify,
    this.onResend,
  }) : super(key: key);

  String _formatPhone(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) return '+91 $digits';
    if (value.startsWith('+')) return value;
    return '+91 $digits';
  }

  String _formatTimer(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final enterCodeText =
        (getTranslated('enter_otp_digit_code_sent_to', context) ??
                'Enter %s digit code send to')
            .replaceAll('%s', '$otpLength');
    final resendInText =
        (getTranslated('resend_otp_in', context) ?? 'Resend OTP in %s')
            .replaceAll('%s', _formatTimer(secondsRemaining));

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(
                Icons.arrow_back,
                color: Color(0xFF1A1A1A),
                size: 24,
              ),
              padding: const EdgeInsets.only(left: 12, top: 8),
              alignment: Alignment.centerLeft,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      getTranslated('verify_otp', context) ?? 'Verify OTP',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      enterCodeText,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Color(0xFF9E9E9E),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatPhone(phone),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 36),
                    OtpBoxInput(
                      length: otpLength,
                      value: otpCode,
                      onChanged: onOtpChanged,
                      activeColor: purple,
                    ),
                    const SizedBox(height: 28),
                    Center(
                      child: canResend
                          ? GestureDetector(
                              onTap: onResend,
                              child: Text(
                                getTranslated('resend_otp', context) ??
                                    'Resend OTP',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: purple,
                                ),
                              ),
                            )
                          : Text(
                              resendInText,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF9E9E9E),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: isVerifyEnabled && !isLoading ? onVerify : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    disabledBackgroundColor: purple.withOpacity(0.45),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          getTranslated('verify', context) ?? 'Verify',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OtpBoxInput extends StatefulWidget {
  final int length;
  final String value;
  final ValueChanged<String> onChanged;
  final Color activeColor;

  const OtpBoxInput({
    Key? key,
    required this.length,
    required this.value,
    required this.onChanged,
    required this.activeColor,
  }) : super(key: key);

  @override
  State<OtpBoxInput> createState() => _OtpBoxInputState();
}

class _OtpBoxInputState extends State<OtpBoxInput> {
  late TextEditingController _controller;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
    _focusNode = FocusNode();
  }

  @override
  void didUpdateWidget(covariant OtpBoxInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = 48.0;
    final spacing = 10.0;
    final boxWidth =
        (screenWidth - horizontalPadding - (spacing * (widget.length - 1))) /
            widget.length;

    return GestureDetector(
      onTap: () => _focusNode.requestFocus(),
      behavior: HitTestBehavior.opaque,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            height: 56,
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              maxLength: widget.length,
              autofocus: true,
              showCursor: false,
              enableSuggestions: false,
              autocorrect: false,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(color: Colors.transparent, fontSize: 1),
              decoration: const InputDecoration(
                counterText: '',
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: widget.onChanged,
            ),
          ),
          IgnorePointer(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(widget.length, (index) {
                final hasDigit = index < widget.value.length;
                final isActive = index == widget.value.length;

                return Container(
                  width: boxWidth.clamp(44.0, 52.0),
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: hasDigit || isActive
                          ? widget.activeColor
                          : const Color(0xFFE0E0E0),
                      width: hasDigit || isActive ? 1.8 : 1.2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: hasDigit
                      ? Text(
                          widget.value[index],
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1A1A1A),
                          ),
                        )
                      : Align(
                          alignment: const Alignment(0, 0.35),
                          child: Text(
                            '-',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey.shade400,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
