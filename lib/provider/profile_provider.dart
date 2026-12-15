import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:sixvalley_vendor_app/data/model/body/seller_body.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/api_response.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/error_response.dart';
import 'package:sixvalley_vendor_app/data/model/response/response_model.dart';
import 'package:sixvalley_vendor_app/data/model/response/referral_history_model.dart';
import 'package:sixvalley_vendor_app/data/model/response/seller_info.dart';
import 'package:sixvalley_vendor_app/data/model/response/withdraw_model.dart';
import 'package:sixvalley_vendor_app/data/repository/profile_repo.dart';
import 'package:sixvalley_vendor_app/helper/api_checker.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/main.dart';
import 'package:sixvalley_vendor_app/provider/transaction_provider.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/screens/Subcriptionplans/app_token_data.dart';

import '../data/model/response/kyc_model.dart';
import 'package:provider/provider.dart';

class ProfileProvider with ChangeNotifier {
  final ProfileRepo? profileRepo;

  ProfileProvider({required this.profileRepo});

  SellerModel? _userInfoModel;
  SellerModel? get userInfoModel => _userInfoModel;
  int? _userId;
  KYCModel? _kycInfoModel;
  int? get userId => _userId;
  KYCModel? get kycInfoModel => _kycInfoModel;
  String? _profileImage;
  String? get profileImage => _profileImage;
  bool _isDeleting = false;
  bool get isDeleting => _isDeleting;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  // True only while a profile update request is in progress (not while
  // seller-info is being fetched), so the Update button doesn't spin on open.
  bool _isUpdatingProfile = false;
  bool get isUpdatingProfile => _isUpdatingProfile;
  bool _isReferralHistoryLoading = false;
  bool get isReferralHistoryLoading => _isReferralHistoryLoading;
  ReferralHistoryModel? _referralHistory;
  ReferralHistoryModel? get referralHistory => _referralHistory;

  WithdrawModel? withdrawModel;
  List<WithdrawModel> methodList = [];
  int? methodSelectedIndex = 0;
  List<int?> methodsIds = [];
  int _subscriptionStatus = 0;
  int get subscriptionStatus => _subscriptionStatus;
  bool get isSubscribed => _subscriptionStatus == 1;
  Future<ResponseModel>? _sellerInfoInFlight;

  Future<ResponseModel> getSellerInfo() async {
    // Deduplicate parallel / rapid seller-info calls (prevents 429).
    if (_sellerInfoInFlight != null) return _sellerInfoInFlight!;
    _sellerInfoInFlight = _fetchSellerInfo();
    try {
      return await _sellerInfoInFlight!;
    } finally {
      _sellerInfoInFlight = null;
    }
  }

  Future<ResponseModel> _fetchSellerInfo() async {
    _isLoading = true;
    notifyListeners();
    ResponseModel responseModel;
    ApiResponse apiResponse = await profileRepo!.getSellerInfo();
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      _userInfoModel = SellerModel.fromJson(apiResponse.response!.data);
      _userId = _userInfoModel!.id;
      final isSub = _userInfoModel!.isSubscribed ?? 0;
      final subscription = _userInfoModel!.subscription ?? 0;
      final planStatus = _userInfoModel!.planStatus ?? 0;
      _subscriptionStatus =
          (isSub == 1 || subscription > 0 || planStatus == 1) ? 1 : 0;
      await MyToken.setUserID(_userId.toString());
      await MyToken.setUserType(_userInfoModel!.type ?? '');
      _profileImage = _userInfoModel!.image;
      responseModel = ResponseModel(true, 'successful');
    } else {
      String? errorMessage;
      if (apiResponse.error is String) {
        errorMessage = apiResponse.error.toString();
      } else {
        errorMessage = apiResponse.error.errors[0].message;
      }
      if (kDebugMode) {
        print(errorMessage);
      }
      responseModel = ResponseModel(false, errorMessage);
      ApiChecker.checkApi(apiResponse);
    }
    _isLoading = false;
    notifyListeners();
    return responseModel;
  }

  Future<void> getReferralHistory() async {
    _isReferralHistoryLoading = true;
    notifyListeners();
    ApiResponse apiResponse = await profileRepo!.getReferralHistory();
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      final body = apiResponse.response!.data;
      Map<String, dynamic>? data;
      if (body is Map<String, dynamic>) {
        if (body['data'] is Map<String, dynamic>) {
          data = body['data'] as Map<String, dynamic>;
        } else {
          data = body;
        }
      }
      if (data != null) {
        _referralHistory = ReferralHistoryModel.fromJson(data);
      }
    } else {
      ApiChecker.checkApi(apiResponse);
    }
    _isReferralHistoryLoading = false;
    notifyListeners();
  }

  Future<KYCModel?> getUserKYC(BuildContext context, String userId) async {
    String userID = '-1';
    ApiResponse apiResponse = await profileRepo!.getKYC(userId);
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      _kycInfoModel = KYCModel.fromJson(apiResponse.response!.data["data"]);
      userID = _kycInfoModel!.user_id.toString();
      // _balance = _userInfoModel!.walletBalance;
    } else {
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
    return kycInfoModel;
  }

  Future<ResponseModel> updateKYC(KYCModel updateUserModel, File? pan,
      File? addharf, File? addharb, File? passBook, String token) async {
    _isLoading = true;
    notifyListeners();

    ResponseModel responseModel;
    http.StreamedResponse response = await profileRepo!
        .updateKYCR(updateUserModel, pan, addharf, addharb, passBook, token);
    _isLoading = false;
    if (response.statusCode == 200) {
      Map map = jsonDecode(await response.stream.bytesToString());
      print("object RESPOMSE $map");
      bool? message = map["status"];
      // _userInfoModel = updateUserModel;
      responseModel = ResponseModel(true, map.toString());
      if (kDebugMode) {
        print(message);
      }
    } else {
      if (kDebugMode) {
        print('${response.statusCode} ${response.reasonPhrase}');
      }
      responseModel = ResponseModel(
        false,
        '${response.statusCode} ${response.reasonPhrase}',
      );
    }

    notifyListeners();
    return responseModel;
  }

  Future<ResponseModel> updateUserInfo(
    SellerModel updateUserModel,
    SellerBody seller,
    File? file,
    String token,
    String password,
    List<File> multipleFiles,
    List<File> pdfFiles,
    List<String> availability, {
    String facebook = '',
    String twitter = '',
    String instagram = '',
    String youtube = '',
    String website = '',
  }) async {
    _isLoading = true;
    _isUpdatingProfile = true;
    notifyListeners();
    print("deeeeeeeeedddddd $multipleFiles");
    ResponseModel responseModel;
    http.StreamedResponse response = await profileRepo!.updateProfile(
      updateUserModel,
      seller,
      file,
      token,
      password,
      multipleFiles,
      pdfFiles,
      availability,
      facebook: facebook,
      twitter: twitter,
      instagram: instagram,
      youtube: youtube,
      website: website,
    );
    _isLoading = false;
    _isUpdatingProfile = false;
    if (response.statusCode == 200) {
      String message = 'Success';
      _userInfoModel = updateUserModel;
      responseModel = ResponseModel(true, message);
      if (kDebugMode) {
        print(message);
      }
    } else {
      if (kDebugMode) {
        print('${response.statusCode} ${response.reasonPhrase}');
      }
      responseModel = ResponseModel(
          false, '${response.statusCode} ${response.reasonPhrase}');
    }
    notifyListeners();
    return responseModel;
  }

  bool _isChangingPassword = false;
  bool get isChangingPassword => _isChangingPassword;

  /// New auth token issued by the server after a successful password change
  /// (the server signs out other sessions by rotating the token).
  String? _changedPasswordToken;
  String? get changedPasswordToken => _changedPasswordToken;

  Future<ResponseModel> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    _isChangingPassword = true;
    _changedPasswordToken = null;
    notifyListeners();

    final apiResponse = await profileRepo!.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );

    _isChangingPassword = false;
    ResponseModel responseModel;
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      final data = apiResponse.response!.data;
      if (data is Map && data['token'] != null) {
        _changedPasswordToken = data['token'].toString();
      }
      responseModel = ResponseModel(
          true,
          (data is Map && data['message'] != null)
              ? data['message'].toString()
              : 'Password changed successfully');
    } else {
      String errorMessage = 'Failed to change password';
      final error = apiResponse.error;
      if (error is String && error.isNotEmpty) {
        errorMessage = error;
      } else if (error is ErrorResponse &&
          error.errors != null &&
          error.errors!.isNotEmpty &&
          error.errors!.first.message != null) {
        errorMessage = error.errors!.first.message!;
      }
      responseModel = ResponseModel(false, errorMessage);
    }
    notifyListeners();
    return responseModel;
  }

  List<String> inputValueList = [];
  bool validityCheck = false;

  void checkValidity() {
    for (int i = 0; i < inputValueList.length; i++) {
      if (inputValueList[i].isEmpty) {
        inputValueList.clear();
        validityCheck = true;
        notifyListeners();
      }
    }
  }

  Future<ApiResponse> updateBalance({
    required String holderName,
    required String bankName,
    required String branch,
    required String accountNo,
    required String ifscCode,
    required String amount,
    required BuildContext context,
  }) async {
    _isLoading = true;
    notifyListeners();

    ApiResponse apiResponse = await profileRepo!.withdrawBalance(
      holderName: holderName,
      bankName: bankName,
      branch: branch,
      accountNo: accountNo,
      ifscCode: ifscCode,
      amount: amount,
    );
    if (kDebugMode) {
      print(
          'withdraw => holder:$holderName bank:$bankName branch:$branch account:$accountNo ifsc:$ifscCode amount:$amount');
    }

    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      Navigator.pop(Get.context!);
      await getSellerInfo();
      // Refresh the withdraw history keeping the selected status filter.
      final transactionProvider =
          Provider.of<TransactionProvider>(Get.context!, listen: false);
      await transactionProvider.getTransactionList(
          Get.context!,
          transactionProvider
              .statusForIndex(transactionProvider.transactionTypeIndex),
          '',
          '');
      _isLoading = false;
      showCustomSnackBar(
          getTranslated('withdraw_request_sent_successfully', Get.context!),
          Get.context!,
          isToaster: true,
          isError: false);
    } else {
      _isLoading = false;
      ApiChecker.checkApi(apiResponse);
    }

    notifyListeners();
    return apiResponse;
  }

  Future<ApiResponse> deleteCustomerAccount(BuildContext context) async {
    _isDeleting = true;
    notifyListeners();
    ApiResponse apiResponse = await profileRepo!.deleteUserAccount();
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      _isLoading = false;
      _isDeleting = false;
      Map map = apiResponse.response!.data;
      String? message = map['message'];
      showCustomSnackBar(message, Get.context!,
          isToaster: true, isError: false);
    } else {
      _isLoading = false;
      _isDeleting = false;
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
    return apiResponse;
  }

  void setTitle(int index, String title) {
    inputFieldControllerList[index].text = title;
  }

  List<TextEditingController> inputFieldControllerList = [];
  void getInputFieldList() {
    inputFieldControllerList = [];
    if (methodList.isNotEmpty) {
      for (int i = 0;
          i < methodList[methodSelectedIndex!].methodFields!.length;
          i++) {
        inputFieldControllerList.add(TextEditingController());
      }
    }
  }

  List<String?> keyList = [];

  void setMethodTypeIndex(int? index, {bool notify = true}) {
    methodSelectedIndex = index;
    keyList = [];
    if (methodList.isNotEmpty) {
      for (int i = 0;
          i < methodList[methodSelectedIndex!].methodFields!.length;
          i++) {
        keyList
            .add(methodList[methodSelectedIndex!].methodFields![i].inputName);
      }
      getInputFieldList();
    }

    if (notify) {
      notifyListeners();
    }
  }

  Future<void> getWithdrawMethods(BuildContext context) async {
    methodList = [];
    methodsIds = [];
    ApiResponse response = await profileRepo!.getDynamicWithDrawMethod();
    if (response.response != null && response.response!.statusCode == 200) {
      final data = response.response!.data;
      final List methods = data is List
          ? data
          : (data is Map && data['data'] is List)
              ? data['data'] as List
              : [];
      for (final method in methods) {
        methodList.add(WithdrawModel.fromJson(method));
      }
      if (methodList.isNotEmpty) {
        methodSelectedIndex = 0;
        setMethodTypeIndex(0, notify: false);
        for (int index = 0; index < methodList.length; index++) {
          methodsIds.add(methodList[index].id);
        }
      }
    } else if (response.response != null) {
      ApiChecker.checkApi(response);
    }

    notifyListeners();
  }
}
