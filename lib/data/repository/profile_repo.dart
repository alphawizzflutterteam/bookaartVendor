import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_vendor_app/data/datasource/remote/dio/dio_client.dart';
import 'package:sixvalley_vendor_app/data/datasource/remote/exception/api_error_handler.dart';
import 'package:sixvalley_vendor_app/data/model/body/seller_body.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/api_response.dart';
import 'package:sixvalley_vendor_app/data/model/response/seller_info.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';

import '../model/response/kyc_model.dart';

class ProfileRepo {
  final DioClient? dioClient;
  final SharedPreferences? sharedPreferences;
  ProfileRepo({required this.dioClient, required this.sharedPreferences});

  Future<ApiResponse> getSellerInfo() async {
    try {
      final response = await dioClient!.get(AppConstants.sellerUri);
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> getReferralHistory() async {
    try {
      final response = await dioClient!.get(AppConstants.referralHistoryUri);
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<http.StreamedResponse> updateProfile(
    SellerModel userInfoModel,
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
    http.MultipartRequest request = http.MultipartRequest(
        'POST',
        Uri.parse(
            '${AppConstants.baseUrl}${AppConstants.sellerAndBankUpdate}'));
    request.headers.addAll(<String, String>{'Authorization': 'Bearer $token'});
    Map<String, String> fields = {};
    if (file != null) {
      request.files.add(http.MultipartFile(
          'image', file.readAsBytes().asStream(), file.lengthSync(),
          filename: file.path.split('/').last));
    }
    if (multipleFiles.isNotEmpty) {
      for (var doc in multipleFiles) {
        request.files.add(
          http.MultipartFile(
            'file[]',
            doc.readAsBytes().asStream(),
            doc.lengthSync(),
            filename: doc.path.split('/').last,
          ),
        );
      }
    }
    if (pdfFiles.isNotEmpty) {
      for (var doc in pdfFiles) {
        request.files.add(
          http.MultipartFile(
            'pdf[]',
            doc.readAsBytes().asStream(),
            doc.lengthSync(),
            filename: doc.path.split('/').last,
          ),
        );
      }
    }
    print("reeejdjjdjd ${request.files}");
    fields.addAll(<String, String>{
      '_method': 'put',
      'f_name': userInfoModel.fName!,
      'l_name': userInfoModel.lName!,
      'phone': userInfoModel.phone!,
      'gender': userInfoModel.gender?.trim().toLowerCase() ?? '',
      'type': userInfoModel.type!,
      'address': userInfoModel.address ?? '',
      'state': userInfoModel.state ?? '',
      'city': userInfoModel.city ?? '',
      'area': userInfoModel.area ?? '',
      'zipcode': userInfoModel.zipCode ?? '',
      'description': userInfoModel.description ?? '',
      'seller_category_id': '${userInfoModel.sellerCategoryId ?? ''}',
      'seller_sub_category_id':
          (userInfoModel.sellerSubCategoryIds != null &&
                  userInfoModel.sellerSubCategoryIds!.isNotEmpty)
              ? userInfoModel.sellerSubCategoryIds!.join(',')
              : '${userInfoModel.sellerSubCategoryId ?? ''}',
      'availability': availability.toString(),
      'facebook': facebook,
      'twitter': twitter,
      'instagram': instagram,
      'youtube': youtube,
      'website': website,
    });
    if (password.isNotEmpty) {
      fields.addAll({'password': password});
    }
    if (kDebugMode) {
      print(fields.toString());
    }
    request.fields.addAll(fields);
    http.StreamedResponse response = await request.send();
    var res = await http.Response.fromStream(response);
    return response;
  }

  Future<ApiResponse> changePassword(String password, SellerModel user) async {
    try {
      final response = await dioClient!.post(
        AppConstants.sellerAndBankUpdate,
        data: {
          '_method': 'put',
          'f_name': user.fName ?? '',
          'l_name': user.lName ?? '',
          'phone': user.phone ?? '',
          'type': user.type ?? 'service',
          'address': user.address ?? '',
          'state': user.state ?? '',
          'city': user.city ?? '',
          'area': user.area ?? '',
          'zipcode': user.zipCode ?? '',
          'description': user.description ?? '',
          'seller_category_id': '${user.sellerCategoryId ?? ''}',
          'seller_sub_category_id': '${user.sellerSubCategoryId ?? ''}',
          'password': password,
        },
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> getKYC(String userId) async {
    try {
      Map data = {"user_id": userId, "type": "user"};
      final response = await dioClient!.post(AppConstants.getKYC, data: data);
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<http.StreamedResponse> updateKYCR(KYCModel userInfoModel, File? pan,
      File? addharf, File? addharb, File? passBook, String token) async {
    http.MultipartRequest request = http.MultipartRequest('POST',
        Uri.parse('${AppConstants.baseUrl}${AppConstants.addKYCProfileUri}'));
    // request.headers.addAll(<String, String>{'Authorization': 'Bearer $token'});
    if (pan != null) {
      request.files.add(http.MultipartFile(
          'pan_image', pan.readAsBytes().asStream(), pan.lengthSync(),
          filename: pan.path.split('/').last));
    }
    if (addharf != null) {
      request.files.add(http.MultipartFile(
          'adhar_front', addharf.readAsBytes().asStream(), addharf.lengthSync(),
          filename: addharf.path.split('/').last));
    }
    if (addharb != null) {
      request.files.add(http.MultipartFile(
          'adhar_back', addharb.readAsBytes().asStream(), addharb.lengthSync(),
          filename: addharb.path.split('/').last));
    }
    if (passBook != null) {
      request.files.add(http.MultipartFile('passbook_image',
          passBook.readAsBytes().asStream(), passBook.lengthSync(),
          filename: passBook.path.split('/').last));
    }
    Map<String, String> fields = {};

    fields.addAll(<String, String>{
      '_method': 'post',
      'user_id': userInfoModel.user_id.toString()!,
      'type': "user",
      'pan_number': userInfoModel.pan_number!,
      'adhar_number': userInfoModel.adhar_number!,
      'nomini_name': userInfoModel.nomini_name!,
      'nomini_relation': userInfoModel.nomini_relation!,
      'account_number': userInfoModel.account_number!,
      'holder_name': userInfoModel.holder_name!,
      'ifsc': userInfoModel.ifsc!,
      'bank_name': userInfoModel.bank_name!,
    });

    request.fields.addAll(fields);
    if (kDebugMode) {
      print('========>${fields.toString()}');
    }
    if (kDebugMode) {
      print('========>${request.files.toString()}');
    }
    http.StreamedResponse response = await request.send();

    return response;
  }

  Future<ApiResponse> withdrawBalance({
    required String holderName,
    required String bankName,
    required String branch,
    required String accountNo,
    required String ifscCode,
    required String amount,
  }) async {
    try {
      final fields = <String, dynamic>{
        'holder_name': holderName,
        'bank_name': bankName,
        'branch': branch,
        'account_no': accountNo,
        'ifsc_code': ifscCode,
        'amount': amount,
      };

      if (kDebugMode) {
        print('--withdraw fields = $fields');
      }

      Response response =
          await dioClient!.post(AppConstants.balanceWithdraw, data: fields);

      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> deleteUserAccount() async {
    try {
      final response = await dioClient!.get(AppConstants.deleteAccount);
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> getDynamicWithDrawMethod() async {
    try {
      final response = await dioClient!.get(AppConstants.dynamicWithdrawMethod);
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }
}
