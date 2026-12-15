import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/body/register_model.dart';
import 'package:sixvalley_vendor_app/helper/email_checker.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/auth_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/widgets/info_field_view.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/widgets/registration_form_widgets.dart';

import '../../../provider/shop_provider.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({Key? key}) : super(key: key);

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  static const int _basicStep = 0;
  static const int _artistStep = 1;

  int _currentStep = _basicStep;
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _goToArtistStep() {
    setState(() => _currentStep = _artistStep);
    _scrollToTop();
  }

  void _goToBasicStep() {
    setState(() => _currentStep = _basicStep);
    _scrollToTop();
  }

  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    });
  }

  List<String> _splitFullName(String fullName) {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return ['', ''];
    if (parts.length == 1) return [parts.first, '.'];
    return [parts.first, parts.sublist(1).join(' ')];
  }

  bool _isValidFullName(String name) {
    final trimmed = name.trim();
    if (trimmed.length < 2) return false;
    return RegExp(r'^[a-zA-Z]+(?:\s+[a-zA-Z]+)*$').hasMatch(trimmed);
  }

  String? _validateFullName(String fullName) {
    if (fullName.isEmpty) {
      return getTranslated('first_name_is_required', context) ??
          'Full name is required';
    }
    if (!_isValidFullName(fullName)) {
      return getTranslated('enter_valid_full_name', context) ??
          'Enter a valid full name (letters only, min 2 characters)';
    }
    return null;
  }

  bool _isValidGst(String gst) {
    return AppConstants.gstPattern.hasMatch(gst.trim().toUpperCase());
  }

  String? _validateGst(String gst) {
    if (gst.isEmpty) return null;
    if (!_isValidGst(gst)) {
      return getTranslated('enter_valid_gst_number', context) ??
          'Enter a valid 15-character GST number';
    }
    return null;
  }

  void _handleNext(AuthProvider authProvider) {
    final fullName = authProvider.firstNameController.text.trim();
    final nameError = _validateFullName(fullName);

    if (nameError != null) {
      showCustomSnackBar(nameError, context);
    } else if (authProvider.selectedGender == null ||
        authProvider.selectedGender!.trim().isEmpty) {
      showCustomSnackBar(
        getTranslated('select_gender', context) ?? 'Please select gender',
        context,
      );
    } else if (authProvider.emailController.text.trim().isEmpty) {
      showCustomSnackBar(
        getTranslated('email_is_required', context) ?? 'Email is required',
        context,
      );
    } else if (EmailChecker.isNotValid(
        authProvider.emailController.text.trim())) {
      showCustomSnackBar(
        getTranslated('email_is_ot_valid', context),
        context,
      );
    } else if (authProvider.phoneController.text
        .replaceAll(RegExp(r'\s'), '')
        .trim()
        .isEmpty) {
      showCustomSnackBar(
        getTranslated('phone_is_required', context),
        context,
      );
    } else if (authProvider.phoneController.text
            .replaceAll(RegExp(r'\s'), '')
            .trim()
            .length !=
        10) {
      showCustomSnackBar(
        getTranslated('phone_number_is_not_valid', context),
        context,
      );
    } else if (authProvider.passwordController.text.trim().isEmpty) {
      showCustomSnackBar(
        getTranslated('password_is_required', context),
        context,
      );
    } else if (authProvider.passwordController.text.trim().length < 8) {
      showCustomSnackBar(
        getTranslated('password_minimum_length_is_6', context),
        context,
      );
    } else if (authProvider.confirmPasswordController.text.trim().isEmpty) {
      showCustomSnackBar(
        getTranslated('confirm_password_is_required', context),
        context,
      );
    } else if (authProvider.passwordController.text.trim() !=
        authProvider.confirmPasswordController.text.trim()) {
      showCustomSnackBar(
        getTranslated('password_is_mismatch', context),
        context,
      );
    } else {
      FocusScope.of(context).unfocus();
      _goToArtistStep();
    }
  }

  void _handleSubmit(AuthProvider authProvider) {
    final fullName = authProvider.firstNameController.text.trim();
    final nameParts = _splitFullName(fullName);
    final nameError = _validateFullName(fullName);
    final gstError = _validateGst(authProvider.gstController.text.trim());

    if (nameError != null) {
      showCustomSnackBar(nameError, context);
    } else if (authProvider.selectedGender == null ||
        authProvider.selectedGender!.trim().isEmpty) {
      showCustomSnackBar(
        getTranslated('select_gender', context) ?? 'Please select gender',
        context,
      );
    } else if (authProvider.emailController.text.trim().isEmpty) {
      showCustomSnackBar(
        getTranslated('email_is_required', context) ?? 'Email is required',
        context,
      );
    } else if (EmailChecker.isNotValid(
        authProvider.emailController.text.trim())) {
      showCustomSnackBar(
        getTranslated('email_is_ot_valid', context),
        context,
      );
    } else if (authProvider.phoneController.text
        .replaceAll(RegExp(r'\s'), '')
        .trim()
        .isEmpty) {
      showCustomSnackBar(
        getTranslated('phone_is_required', context),
        context,
      );
    } else if (authProvider.phoneController.text
            .replaceAll(RegExp(r'\s'), '')
            .trim()
            .length !=
        10) {
      showCustomSnackBar(
        getTranslated('phone_number_is_not_valid', context),
        context,
      );
    } else if (authProvider.passwordController.text.trim().isEmpty) {
      showCustomSnackBar(
        getTranslated('password_is_required', context),
        context,
      );
    } else if (authProvider.passwordController.text.trim().length < 8) {
      showCustomSnackBar(
        getTranslated('password_minimum_length_is_6', context),
        context,
      );
    } else if (authProvider.confirmPasswordController.text.trim().isEmpty) {
      showCustomSnackBar(
        getTranslated('confirm_password_is_required', context),
        context,
      );
    } else if (authProvider.passwordController.text.trim() !=
        authProvider.confirmPasswordController.text.trim()) {
      showCustomSnackBar(
        getTranslated('password_is_mismatch', context),
        context,
      );
    } else if (authProvider.shopNameController.text.trim().isEmpty) {
      showCustomSnackBar(
        getTranslated('shop_name_is_required', context),
        context,
      );
    } else if (gstError != null) {
      showCustomSnackBar(gstError, context);
    } else if (authProvider.adharController.text.trim().isNotEmpty &&
        authProvider.adharController.text.trim().length != 12) {
      showCustomSnackBar(
        getTranslated('enter_valid_aadhaar_number', context) ??
            'Enter a valid 12-digit Aadhaar number',
        context,
      );
    } else if (authProvider.shopAddressController.text.trim().isEmpty) {
      showCustomSnackBar(
        getTranslated('shop_address_is_required', context),
        context,
      );
    } else if (Provider.of<SellerProvider>(context, listen: false)
            .selectedSellerCate ==
        null) {
      showCustomSnackBar(
        getTranslated('please_select_category', context) ??
            'Please select category',
        context,
      );
    } else if (Provider.of<SellerProvider>(context, listen: false)
            .selectedSellerSubCateId ==
        null) {
      showCustomSnackBar(
        getTranslated('please_select_sub_category', context) ??
            'Please select sub category',
        context,
      );
    } else if (authProvider.shopLogo == null) {
      showCustomSnackBar(
        getTranslated('shop_logo_is_required', context) ??
            'Business Logo is Required',
        context,
      );
    } else {
      final registerModel = RegisterModel(
        fName: nameParts[0],
        lName: nameParts[1],
        phone: authProvider.phoneController.text.replaceAll(RegExp(r'\s'), ''),
        email: authProvider.emailController.text.trim(),
        password: authProvider.passwordController.text.trim(),
        confirmPassword: authProvider.confirmPasswordController.text.trim(),
        shopName: authProvider.shopNameController.text.trim(),
        shopAddress: authProvider.shopAddressController.text.trim(),
        area: authProvider.areaController.text.trim(),
        gstNumber: authProvider.gstController.text.trim().toUpperCase(),
        city: authProvider.cityController.text.trim(),
        state: authProvider.stateController.text.trim(),
        zipCode: authProvider.zipCodeController.text.trim(),
        sellerCategory: Provider.of<SellerProvider>(context, listen: false)
            .selectedSellerCateId
            .toString(),
        sellerSubCategory: Provider.of<SellerProvider>(context, listen: false)
            .selectedSellerSubCateId
            .toString(),
        aadharNumber: authProvider.adharController.text.trim(),
        referalCode: authProvider.referalCodeController.text.trim(),
        gender: authProvider.selectedGender,
      );
      authProvider.registration(context, registerModel).then((value) {
        if (!mounted) return;
        if (value.response!.statusCode == 200) {
          showCustomSnackBar(
            getTranslated('you_are_successfully_registered', context) ??
                'You are successfully registered',
            context,
            isError: false,
          );
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const AuthScreen()),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final topInset = mediaQuery.padding.top;

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: true,
        body: Consumer<AuthProvider>(builder: (context, authProvider, _) {
          final isBasicStep = _currentStep == _basicStep;
          final headerHeight =
              isBasicStep ? screenHeight * 0.36 : screenHeight * 0.34;
          final cardTop =
              isBasicStep ? screenHeight * 0.30 : screenHeight * 0.28;

          return Stack(
            children: [
              Column(
                children: [
                  SizedBox(
                    height: headerHeight,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          isBasicStep
                              ? Images.basicDetailsBackground
                              : Images.artistDetailsBackground,
                          fit: BoxFit.cover,
                        ),
                        Positioned(
                          top: topInset + 8,
                          left: 8,
                          child: IconButton(
                            onPressed: () {
                              if (isBasicStep) {
                                Navigator.pop(context);
                              } else {
                                _goToBasicStep();
                              }
                            },
                            icon: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                        Positioned(
                          top: topInset + 12,
                          left: 52,
                          child: Container(
                            width: 46,
                            height: 46,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(10),
                            child: Image.asset(
                              Images.bookaartIcon,
                              color: RegistrationFormStyles.purple,
                              colorBlendMode: BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                top: cardTop,
                bottom: 0,
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 16,
                        offset: Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          controller: _scrollController,
                          padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              RegistrationSectionHeader(
                                title: isBasicStep
                                    ? (getTranslated('basic_details', context) ??
                                        'Basic Details')
                                    : (getTranslated('artist_details', context) ??
                                        'Artist Details'),
                                subtitle: isBasicStep
                                    ? (getTranslated(
                                          'fill_up_basic_details',
                                          context,
                                        ) ??
                                        'Fill up your basic details')
                                    : (getTranslated(
                                          'fill_up_artist_details',
                                          context,
                                        ) ??
                                        'Fill up artist details'),
                              ),
                              const SizedBox(height: 28),
                              if (isBasicStep)
                                InfoFieldVIew(
                                  key: ValueKey(
                                    'basic_details_${Localizations.localeOf(context).languageCode}',
                                  ),
                                )
                              else
                                InfoFieldVIew(
                                  key: ValueKey(
                                    'artist_details_${Localizations.localeOf(context).languageCode}',
                                  ),
                                  isShopInfo: true,
                                ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          24,
                          8,
                          24,
                          16 + MediaQuery.of(context).viewPadding.bottom,
                        ),
                        child: isBasicStep
                            ? RegistrationPrimaryButton(
                                label: getTranslated('continue', context) ??
                                    'Continue',
                                isLoading: authProvider.isLoading,
                                onPressed: () => _handleNext(authProvider),
                              )
                            : Row(
                                children: [
                                  SizedBox(
                                    width: 110,
                                    height: 52,
                                    child: OutlinedButton(
                                      onPressed: () => _goToBasicStep(),
                                      style: OutlinedButton.styleFrom(
                                        side: const BorderSide(
                                          color: RegistrationFormStyles
                                              .borderColor,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                      ),
                                      child: Text(
                                        getTranslated('back', context) ??
                                            'Back',
                                        style: const TextStyle(
                                          color:
                                              RegistrationFormStyles.labelColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: RegistrationPrimaryButton(
                                      label: getTranslated('submit', context) ??
                                          'Submit',
                                      isLoading: authProvider.isLoading,
                                      onPressed:
                                          authProvider.isTermsAndCondition!
                                              ? () =>
                                                  _handleSubmit(authProvider)
                                              : null,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
