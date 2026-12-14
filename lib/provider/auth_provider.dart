import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sixvalley_vendor_app/data/model/body/register_model.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/api_response.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/error_response.dart';
import 'package:sixvalley_vendor_app/data/model/response/response_model.dart';
import 'package:sixvalley_vendor_app/data/repository/auth_repo.dart';
import 'package:sixvalley_vendor_app/helper/api_checker.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/main.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/WaitinScreen.dart';

class AuthProvider with ChangeNotifier {
  final AuthRepo? authRepo;
  AuthProvider({required this.authRepo});
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  final String _loginErrorMessage = '';
  String get loginErrorMessage => _loginErrorMessage;
  XFile? _sellerProfileImage;
  XFile? _shopLogo;
  XFile? _aadhar;
  XFile? _aadharBack;
  XFile? _panCard;
  XFile? _shopBanner;
  XFile? secondaryBanner;
  XFile? get sellerProfileImage => _sellerProfileImage;
  XFile? get shopLogo => _shopLogo;
  XFile? get shopBanner => _shopBanner;
  XFile? get aadharCard => _aadhar;
  XFile? get aadharBack => _aadharBack;
  XFile? get panCard => _panCard;
  bool? _isTermsAndCondition = false;
  bool? get isTermsAndCondition => _isTermsAndCondition;
  bool _isActiveRememberMe = false;
  bool get isActiveRememberMe => _isActiveRememberMe;
  int _selectionTabIndex = 1;
  int get selectionTabIndex => _selectionTabIndex;

  TextEditingController firstNameController = TextEditingController();
  TextEditingController referalCodeController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  TextEditingController shopNameController = TextEditingController();
  TextEditingController shopAddressController = TextEditingController();
  TextEditingController latController = TextEditingController();
  TextEditingController longController = TextEditingController();
  TextEditingController typeController = TextEditingController(text: 'service');
  TextEditingController cityController = TextEditingController();
  TextEditingController zipCodeController = TextEditingController();
  TextEditingController stateController = TextEditingController();
  TextEditingController areaController = TextEditingController();
  TextEditingController gstController = TextEditingController();
  TextEditingController adharController = TextEditingController();

  /// Selected gender for signup API: male / female / other
  String? selectedGender;

  void setSelectedGender(String? value) {
    selectedGender = value;
    notifyListeners();
  }

  FocusNode firstNameNode = FocusNode();
  FocusNode referalCodeNode = FocusNode();
  FocusNode lastNameNode = FocusNode();
  FocusNode emailNode = FocusNode();
  FocusNode phoneNode = FocusNode();
  FocusNode passwordNode = FocusNode();
  FocusNode confirmPasswordNode = FocusNode();
  FocusNode shopNameNode = FocusNode();
  FocusNode shopAddressNode = FocusNode();
  FocusNode cityNode = FocusNode();
  FocusNode stateNode = FocusNode();
  FocusNode gstNode = FocusNode();
  FocusNode adharNode = FocusNode();
  FocusNode areaNode = FocusNode();
  int _selectedIndex = 0;
  int get selectedIndex => _selectedIndex;

  Future<ApiResponse> login(BuildContext context,
      {String? mobile,
      String? password,
      String? deviceToken,
      required bool isOtpLogin,
      String? otp}) async {
    _isLoading = true;
    notifyListeners();

    String? token = await FirebaseMessaging.instance.getToken();
    ApiResponse apiResponse = await authRepo!.login(
        mobile: mobile,
        password: password,
        isOtpLogin: isOtpLogin,
        deviceToken: token,
        otp: otp);

    _isLoading = false;
    final hasToken = _loginHasToken(apiResponse);
    final loginError = _getLoginErrorInfo(apiResponse);
    final apiMessage = _extractApiMessageFromBody(apiResponse);

    if (apiMessage.isNotEmpty) {
      showCustomSnackBar(apiMessage, Get.context!, isError: !hasToken);
    }

    if (hasToken) {
      final data = _normalizeResponseData(apiResponse.response!.data);
      await authRepo!.saveUserToken(data['token'].toString());
    } else if (loginError['message'] ==
        'Invalid credential or account no verified yet') {
      Navigator.push(
          context, MaterialPageRoute(builder: (context) => WaitingScreen()));
    }
    notifyListeners();
    return apiResponse;
  }

  /// Login messages only from API response body — no static/fallback text.
  String _extractApiMessageFromBody(ApiResponse apiResponse) {
    if (apiResponse.response?.data == null) return '';

    final data = _normalizeResponseData(apiResponse.response!.data);
    final errorsMessage = _messageFromErrorsData(data);
    if (errorsMessage.isNotEmpty) return errorsMessage;

    return data['message']?.toString() ?? '';
  }

  Map<String, String> _getLoginErrorInfo(ApiResponse apiResponse) {
    if (apiResponse.response?.data == null) {
      return {'code': '', 'message': ''};
    }

    final data = _normalizeResponseData(apiResponse.response!.data);
    final errorsMessage = _messageFromErrorsData(data);
    if (errorsMessage.isNotEmpty) {
      return {
        'code': _codeFromErrorsData(data),
        'message': errorsMessage,
      };
    }

    final topMessage = data['message']?.toString() ?? '';
    return {'code': '', 'message': topMessage};
  }

  bool _loginHasToken(ApiResponse apiResponse) {
    if (apiResponse.response?.statusCode != 200) return false;
    final data = _normalizeResponseData(apiResponse.response!.data);
    if (_hasErrorsInData(data)) return false;
    return data['token'] != null && data['token'].toString().isNotEmpty;
  }

  Future<bool> verifyLoginPassword({
    required String mobile,
    required String password,
  }) async {
    final token = await FirebaseMessaging.instance.getToken();
    final apiResponse = await authRepo!.login(
      mobile: mobile,
      password: password,
      isOtpLogin: false,
      deviceToken: token,
    );
    return _loginHasToken(apiResponse);
  }

  bool _hasErrorsInData(Map<String, dynamic> data) {
    final errors = data['errors'];
    return errors is List && errors.isNotEmpty;
  }

  String _messageFromErrorsData(Map<String, dynamic> data) {
    final errors = data['errors'];
    if (errors is! List || errors.isEmpty) return '';

    final first = errors.first;
    if (first is Map) {
      return Map<String, dynamic>.from(first)['message']?.toString() ?? '';
    }
    return '';
  }

  String _codeFromErrorsData(Map<String, dynamic> data) {
    final errors = data['errors'];
    if (errors is! List || errors.isEmpty) return '';

    final first = errors.first;
    if (first is Map) {
      return Map<String, dynamic>.from(first)['code']?.toString() ?? '';
    }
    return '';
  }

  updateSelectedIndex(int index) {
    _selectedIndex = index;
    notifyListeners();
  }

  Future<ResponseModel> forgetPassword(String email) async {
    _isLoading = true;
    notifyListeners();
    ApiResponse apiResponse = await authRepo!.forgetPassword(email);
    _isLoading = false;
    notifyListeners();
    ResponseModel responseModel;
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      responseModel =
          ResponseModel(true, apiResponse.response!.data["message"]);
    } else {
      String? errorMessage;
      if (apiResponse.error is String) {
        if (kDebugMode) {
          print(apiResponse.error.toString());
        }
        errorMessage = apiResponse.error.toString();
      } else {
        ErrorResponse errorResponse = apiResponse.error;
        if (kDebugMode) {
          print(errorResponse.errors![0].message);
        }
        errorMessage = errorResponse.errors![0].message;
      }
      responseModel = ResponseModel(false, errorMessage);
    }
    return responseModel;
  }

  Future<void> updateToken(BuildContext context) async {
    ApiResponse apiResponse = await authRepo!.updateToken();
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
    } else {
      ApiChecker.checkApi(apiResponse);
    }
  }

  void updateTermsAndCondition(bool? value) {
    _isTermsAndCondition = value;
    notifyListeners();
  }

  toggleRememberMe() {
    _isActiveRememberMe = !_isActiveRememberMe;
    notifyListeners();
  }

  void setIndexForTabBar(int index, {bool isNotify = true}) {
    _selectionTabIndex = index;
    if (isNotify) {
      notifyListeners();
    }
  }

  bool isLoggedIn() {
    return authRepo!.isLoggedIn();
  }

  Future<bool> clearSharedData() async {
    return await authRepo!.clearSharedData();
  }

  void saveUserNumberAndPassword(String number, String password) {
    authRepo!.saveUserNumberAndPassword(number, password);
  }

  String getUserEmail() {
    return authRepo!.getUserEmail();
  }

  String getUserPassword() {
    return authRepo!.getUserPassword();
  }

  Future<bool> clearUserEmailAndPassword() async {
    return authRepo!.clearUserNumberAndPassword();
  }

  String getUserToken() {
    return authRepo!.getUserToken();
  }

  String _verificationCode = '';
  String get verificationCode => _verificationCode;
  bool _isEnableVerificationCode = false;
  bool get isEnableVerificationCode => _isEnableVerificationCode;
  String? _verificationMsg = '';
  String? get verificationMessage => _verificationMsg;
  final String _email = '';
  final String _phone = '';
  String get email => _email;
  String get phone => _phone;
  bool _isPhoneNumberVerificationButtonLoading = false;
  bool get isPhoneNumberVerificationButtonLoading =>
      _isPhoneNumberVerificationButtonLoading;

  updateVerificationCode(String query) {
    if (query.length == 6) {
      _isEnableVerificationCode = true;
    } else {
      _isEnableVerificationCode = false;
    }
    _verificationCode = query;
    notifyListeners();
  }

  Future<ResponseModel> verifyOtp(String phone) async {
    _isPhoneNumberVerificationButtonLoading = true;
    _verificationMsg = '';
    notifyListeners();
    ApiResponse apiResponse =
        await authRepo!.verifyOtp(phone, _verificationCode);
    _isPhoneNumberVerificationButtonLoading = false;
    notifyListeners();
    ResponseModel responseModel;
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      responseModel =
          ResponseModel(true, apiResponse.response!.data["message"]);
    } else {
      String? errorMessage;
      if (apiResponse.error is String) {
        if (kDebugMode) {
          print(apiResponse.error.toString());
        }
        errorMessage = apiResponse.error.toString();
      } else {
        ErrorResponse errorResponse = apiResponse.error;
        if (kDebugMode) {
          print(errorResponse.errors![0].message);
        }
        errorMessage = errorResponse.errors![0].message;
      }
      responseModel = ResponseModel(false, errorMessage);
      _verificationMsg = errorMessage;
    }
    notifyListeners();
    return responseModel;
  }

  Future<ResponseModel> resetPassword(String identity, String otp,
      String password, String confirmPassword) async {
    _isPhoneNumberVerificationButtonLoading = true;
    _verificationMsg = '';
    notifyListeners();
    ApiResponse apiResponse =
        await authRepo!.resetPassword(identity, otp, password, confirmPassword);
    _isPhoneNumberVerificationButtonLoading = false;
    notifyListeners();
    ResponseModel responseModel;
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      responseModel =
          ResponseModel(true, apiResponse.response!.data["message"]);
    } else {
      String? errorMessage;
      if (apiResponse.error is String) {
        if (kDebugMode) {
          print(apiResponse.error.toString());
        }
        errorMessage = apiResponse.error.toString();
      } else {
        ErrorResponse errorResponse = apiResponse.error;
        if (kDebugMode) {
          print(errorResponse.errors![0].message);
        }
        errorMessage = errorResponse.errors![0].message;
      }
      responseModel = ResponseModel(false, errorMessage);
      _verificationMsg = errorMessage;
    }
    notifyListeners();
    return responseModel;
  }

  Future<void> pickImage(bool isProfile, bool shopLogo, bool isRemove, bool isAadhar,
      bool isPanCard,
      {bool secondary = false,
      bool isAadharBack = false,
      ImageSource source = ImageSource.gallery}) async {
    if (isRemove) {
      if (isProfile) {
        _sellerProfileImage = null;
      } else if (shopLogo) {
        _shopLogo = null;
      } else if (secondary) {
        secondaryBanner = null;
      } else if (isAadhar) {
        _aadhar = null;
      } else if (isPanCard) {
        _panCard = null;
      } else if (isAadharBack) {
        _aadharBack = null;
      } else {
        _shopBanner = null;
      }
    } else {
      final picked = await ImagePicker().pickImage(
        source: source,
        imageQuality: 80,
      );
      if (picked == null) {
        notifyListeners();
        return;
      }

      if (isProfile) {
        _sellerProfileImage = picked;
      } else if (shopLogo) {
        _shopLogo = picked;
      } else if (secondary) {
        secondaryBanner = picked;
      } else if (isAadhar) {
        _aadhar = picked;
      } else if (isPanCard) {
        _panCard = picked;
      } else if (isAadharBack) {
        _aadharBack = picked;
      } else {
        _shopBanner = picked;
      }
    }

    notifyListeners();
  }

  Future<ApiResponse> registration(
      BuildContext context, RegisterModel registerModel) async {
    _isLoading = true;
    notifyListeners();
    ApiResponse response = await authRepo!.registration(
        _sellerProfileImage,
        _shopLogo,
        _shopBanner,
        secondaryBanner,
        registerModel,
        typeController.text,
        latController.text,
        longController.text,
        _aadhar,
        _panCard,
        _aadharBack);
    if (response.response!.statusCode == 200) {
      _isLoading = false;
      firstNameController.clear();
      lastNameController.clear();
      referalCodeController.clear();
      phoneController.clear();
      emailController.clear();
      passwordController.clear();
      confirmPasswordController.clear();
      shopNameController.clear();
      shopAddressController.clear();
      gstController.clear();
      selectedGender = null;
      //typeController.clear();
      _sellerProfileImage = null;
      _shopLogo = null;
      _shopBanner = null;
      secondaryBanner = null;
      _isRegistrationPhoneVerified = false;
      _registrationOtpCode = '';
      _isEnableRegistrationOtp = false;
      showCustomSnackBar(
          getTranslated("you_are_successfully_registered", Get.context!),
          Get.context!,
          isError: false);
    } else {
      _isLoading = false;
      showCustomSnackBar(
        _registrationErrorMessage(response.response?.data),
        Get.context!,
      );
    }
    _isLoading = false;
    notifyListeners();
    return response;
  }

  String _registrationErrorMessage(dynamic data) {
    dynamic parsed = data;
    if (data is String) {
      try {
        parsed = jsonDecode(data);
      } catch (_) {
        return data;
      }
    }

    if (parsed is Map) {
      final message = parsed['message'];
      if (message is String && message.isNotEmpty) {
        return message;
      }
      if (message is List && message.isNotEmpty) {
        final messages = message
            .map((item) {
              if (item is Map) {
                return item['message']?.toString() ?? '';
              }
              return item.toString();
            })
            .where((text) => text.isNotEmpty)
            .toList();
        if (messages.isNotEmpty) {
          return messages.join('\n');
        }
      }
      final error = parsed['error'];
      if (error is String && error.isNotEmpty) {
        return error;
      }
    }

    return getTranslated('registration_failed', Get.context!) ??
        'Registration failed. Please try again.';
  }

  String? _countryDialCode = '+880';
  String? get countryDialCode => _countryDialCode;

  bool _isRegistrationPhoneVerified = false;
  bool get isRegistrationPhoneVerified => _isRegistrationPhoneVerified;

  int _registrationResendTime = 60;
  int get registrationResendTime => _registrationResendTime;

  String _registrationOtpCode = '';
  String get registrationOtpCode => _registrationOtpCode;

  bool _isEnableRegistrationOtp = false;
  bool get isEnableRegistrationOtp => _isEnableRegistrationOtp;

  bool _isRegistrationOtpLoading = false;
  bool get isRegistrationOtpLoading => _isRegistrationOtpLoading;

  void resetRegistrationPhoneVerification() {
    _isRegistrationPhoneVerified = false;
    _registrationOtpCode = '';
    _isEnableRegistrationOtp = false;
    _registrationResendTime = 60;
    notifyListeners();
  }

  void updateRegistrationOtpCode(String query) {
    _registrationOtpCode = query;
    _isEnableRegistrationOtp = query.length == 6;
    notifyListeners();
  }

  ResponseModel _parseRegistrationOtpResponse(ApiResponse apiResponse) {
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      final data = _normalizeResponseData(apiResponse.response!.data);
      final message = data['message']?.toString() ?? '';
      final statusValue =
          data.containsKey('status') ? data['status'] : data['success'];

      if (_isFailureStatus(statusValue)) {
        return ResponseModel(
            false, message.isNotEmpty ? message : 'Something went wrong');
      }

      if (_isSuccessfulStatus(statusValue) ||
          (statusValue == null &&
              message.isNotEmpty &&
              !_looksLikeErrorMessage(message))) {
        final resendTime = int.tryParse(data['resend_time']?.toString() ?? '');
        _registrationResendTime =
            (resendTime != null && resendTime > 0) ? resendTime : 60;
        return ResponseModel(true, message);
      }

      return ResponseModel(
          false, message.isNotEmpty ? message : 'Something went wrong');
    }

    String? errorMessage;
    if (apiResponse.error is String) {
      errorMessage = apiResponse.error.toString();
    } else if (apiResponse.error != null) {
      ErrorResponse errorResponse = apiResponse.error;
      errorMessage = errorResponse.errors![0].message;
    }
    return ResponseModel(false, errorMessage);
  }

  Map<String, dynamic> _normalizeResponseData(dynamic rawData) {
    if (rawData is Map<String, dynamic>) return rawData;
    if (rawData is Map) return Map<String, dynamic>.from(rawData);
    if (rawData is String && rawData.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawData);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }
    return {};
  }

  bool _isSuccessfulStatus(dynamic value) {
    if (value == true || value == 1) return true;
    if (value is String) {
      final normalized = value.toLowerCase().trim();
      return normalized == 'true' ||
          normalized == '1' ||
          normalized == 'success';
    }
    return false;
  }

  bool _isFailureStatus(dynamic value) {
    if (value == false || value == 0) return true;
    if (value is String) {
      final normalized = value.toLowerCase().trim();
      return normalized == 'false' || normalized == '0' || normalized == 'fail';
    }
    return false;
  }

  bool _looksLikeErrorMessage(String message) {
    final normalized = message.toLowerCase();
    return normalized.contains('invalid') ||
        normalized.contains('fail') ||
        normalized.contains('wrong') ||
        normalized.contains('expired') ||
        normalized.contains('error') ||
        normalized.contains('not match');
  }

  Future<ResponseModel> checkRegisterPhone(
      String emailOrPhone, String type) async {
    _isLoading = true;
    notifyListeners();
    ApiResponse apiResponse =
        await authRepo!.checkRegisterPhone(emailOrPhone, type);
    _isLoading = false;
    notifyListeners();
    return _parseRegistrationOtpResponse(apiResponse);
  }

  Future<ResponseModel> resendRegisterOtp(String phone) async {
    _isRegistrationOtpLoading = true;
    notifyListeners();
    ApiResponse apiResponse = await authRepo!.resendRegisterOtp(phone);
    _isRegistrationOtpLoading = false;
    notifyListeners();
    return _parseRegistrationOtpResponse(apiResponse);
  }

  Future<ResponseModel> verifyRegisterPhone(String phone) async {
    _isRegistrationOtpLoading = true;
    notifyListeners();
    ApiResponse apiResponse =
        await authRepo!.verifyRegisterPhone(phone, _registrationOtpCode.trim());
    _isRegistrationOtpLoading = false;
    notifyListeners();

    final responseModel = _parseRegistrationOtpResponse(apiResponse);
    if (responseModel.isSuccess) {
      _isRegistrationPhoneVerified = true;
      phoneController.text = phone;
      notifyListeners();
    }
    return responseModel;
  }

  void setCountryDialCode(String? setValue) {
    _countryDialCode = setValue;
  }
}
