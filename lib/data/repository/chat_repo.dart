import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:sixvalley_vendor_app/data/datasource/remote/dio/dio_client.dart';
import 'package:sixvalley_vendor_app/data/datasource/remote/exception/api_error_handler.dart';
import 'package:sixvalley_vendor_app/data/model/body/message_body.dart';
import 'package:sixvalley_vendor_app/data/model/response/base/api_response.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';

class ChatRepo {
  final DioClient? dioClient;
  ChatRepo({required this.dioClient});

  Future<ApiResponse> getConversations(int offset, {int limit = 10}) async {
    try {
      final response = await dioClient!.get(
        AppConstants.vendorChatConversationsUri,
        queryParameters: {'limit': limit, 'offset': offset},
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> getConversation(int userId, int offset,
      {int limit = 20}) async {
    try {
      final response = await dioClient!.get(
        '${AppConstants.vendorChatConversationUri}/$userId',
        queryParameters: {'limit': limit, 'offset': offset},
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> sendTextMessage(MessageBody messageBody) async {
    if (kDebugMode) {
      print('vendor-chat send text => ${messageBody.toJson()}');
    }
    try {
      final response = await dioClient!.post(
        AppConstants.vendorChatSendUri,
        data: messageBody.toJson(),
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> sendAttachment({
    required int userId,
    required String messageType,
    required String filePath,
  }) async {
    try {
      final fileName = filePath.split(RegExp(r'[\\/]')).last;
      final formData = FormData.fromMap({
        'user_id': userId,
        'message_type': messageType,
        'attachment': await MultipartFile.fromFile(
          filePath,
          filename: fileName,
        ),
      });

      final response = await dioClient!.post(
        AppConstants.vendorChatSendUri,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> markAsRead(int userId) async {
    try {
      final response = await dioClient!.post(
        AppConstants.vendorChatMarkReadUri,
        data: {'user_id': userId},
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> getUnreadCount() async {
    try {
      final response = await dioClient!.get(
        AppConstants.vendorChatUnreadCountUri,
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Future<ApiResponse> deleteConversation(int userId) async {
    try {
      final response = await dioClient!.delete(
        '${AppConstants.vendorChatDeleteUri}/$userId',
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }
}
