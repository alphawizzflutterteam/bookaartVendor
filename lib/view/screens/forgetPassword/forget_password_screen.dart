import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/view/base/custom_dialog.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/screens/forgetPassword/widget/code_picker_widget.dart';
import 'package:sixvalley_vendor_app/view/screens/forgetPassword/widget/my_dialog.dart';
import 'package:sixvalley_vendor_app/view/screens/forgetPassword/widget/otp_verification_screen.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({Key? key}) : super(key: key);

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  static const Color _purple = Color(0xFF6236B8);

  final TextEditingController _controller = TextEditingController();
  final TextEditingController _numberController = TextEditingController();
  final FocusNode _numberFocus = FocusNode();
  String? _countryDialCode = '880';

  @override
  void initState() {
    _countryDialCode = CountryCode.fromCountryCode(
      Provider.of<SplashProvider>(context, listen: false)
          .configModel!
          .countryCode!,
    ).dialCode;
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    _numberController.dispose();
    _numberFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final isPhoneVerification = Provider.of<SplashProvider>(context,
                listen: false)
            .configModel!
            .forgetPasswordVerification ==
        'phone';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.only(top: topInset + 4, left: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Color(0xFF1A1A1A),
                    size: 20,
                  ),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  children: [
                    Image.asset(
                      Images.bookaartIcon,
                      height: 72,
                      width: 72,
                      color: _purple,
                      colorBlendMode: BlendMode.srcIn,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Bookaart',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: _purple,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 40),
                    const Text(
                      'Recovery Password',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isPhoneVerification
                          ? 'Please enter your detail to recover your portal.'
                          : getTranslated(
                                  'enter_email_for_password_reset', context) ??
                              '',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF9E9E9E),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 32),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        isPhoneVerification
                            ? 'Mobile Number'
                            : getTranslated('email', context) ?? 'Email',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    isPhoneVerification
                        ? _buildPhoneField()
                        : _buildEmailField(),
                    const SizedBox(height: 28),
                    Consumer<AuthProvider>(
                      builder: (context, authProvider, _) {
                        return SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: authProvider.isLoading
                                ? null
                                : () {
                                    late String code;
                                    if (Provider.of<SplashProvider>(context,
                                                listen: false)
                                            .configModel!
                                            .forgetPasswordVerification ==
                                        'phone') {
                                      if (_numberController.text.isEmpty) {
                                        showCustomSnackBar(
                                          getTranslated(
                                              'PHONE_MUST_BE_REQUIRED',
                                              context),
                                          context,
                                        );
                                      } else {
                                        if (_countryDialCode!.contains('+')) {
                                          code = _countryDialCode!
                                              .replaceAll('+', '');
                                        }

                                        Provider.of<AuthProvider>(context,
                                                listen: false)
                                            .forgetPassword(code +
                                                _numberController.text.trim())
                                            .then((value) {
                                          if (!mounted) return;
                                          if (value.isSuccess) {
                                            Navigator.pushAndRemoveUntil(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    VerificationScreen(code +
                                                        _numberController.text
                                                            .trim()),
                                              ),
                                              (route) => false,
                                            );
                                          } else {
                                            showCustomSnackBar(
                                              getTranslated(
                                                  'input_valid_phone_number',
                                                  context),
                                              context,
                                            );
                                          }
                                        });
                                      }
                                    } else {
                                      if (_controller.text.isEmpty) {
                                        showCustomSnackBar(
                                          getTranslated(
                                              'EMAIL_MUST_BE_REQUIRED',
                                              context),
                                          context,
                                        );
                                      } else {
                                        Provider.of<AuthProvider>(context,
                                                listen: false)
                                            .forgetPassword(_controller.text)
                                            .then((value) {
                                          if (!mounted) return;
                                          if (value.isSuccess) {
                                            final currentFocus =
                                                FocusScope.of(context);
                                            if (!currentFocus.hasPrimaryFocus) {
                                              currentFocus.unfocus();
                                            }
                                            _controller.clear();

                                            showAnimatedDialog(
                                              context,
                                              MyDialog(
                                                icon: Icons.send,
                                                title: getTranslated(
                                                    'sent', context),
                                                description: getTranslated(
                                                    'recovery_link_sent',
                                                    context),
                                                rotateAngle: 5.5,
                                              ),
                                              dismissible: false,
                                            );
                                          } else {
                                            showCustomSnackBar(
                                                value.message, context);
                                          }
                                        });
                                      }
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _purple,
                              disabledBackgroundColor:
                                  _purple.withValues(alpha: 0.6),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: authProvider.isLoading
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    Provider.of<SplashProvider>(context,
                                                    listen: false)
                                                .configModel!
                                                .forgetPasswordVerification ==
                                            'phone'
                                        ? getTranslated('send_otp', context)!
                                        : getTranslated(
                                            'send_email', context)!,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoneField() {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: Row(
        children: [
          CodePickerWidget(
            onChanged: (CountryCode countryCode) {
              _countryDialCode = countryCode.dialCode;
            },
            initialSelection: _countryDialCode,
            favorite: [_countryDialCode!],
            showDropDownButton: true,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            showFlagMain: true,
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1A1A),
            ),
          ),
          Container(
            width: 1,
            height: 28,
            color: const Color(0xFFE8E8E8),
          ),
          Expanded(
            child: TextField(
              controller: _numberController,
              focusNode: _numberFocus,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                counterText: '',
                hintText: getTranslated('number_hint', context),
                hintStyle: const TextStyle(
                  color: Color(0xFFBDBDBD),
                  fontSize: 15,
                ),
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmailField() {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: TextField(
        controller: _controller,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          hintText: getTranslated('ENTER_YOUR_EMAIL', context),
          hintStyle: const TextStyle(
            color: Color(0xFFBDBDBD),
            fontSize: 15,
          ),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 12, right: 8),
            child: Image.asset(
              Images.emailIcon,
              width: 20,
              height: 20,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 40,
            minHeight: 20,
          ),
        ),
      ),
    );
  }
}
