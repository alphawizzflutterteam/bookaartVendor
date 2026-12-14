import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../model/response/base/error_response.dart';

class ApiErrorHandler {
  static Map<String, dynamic> _normalizeData(dynamic rawData) {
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

  static dynamic getMessage(error) {
    dynamic errorDescription = "";
    if (error is Exception) {
      try {
        if (error is DioException) {
          switch (error.type) {
            case DioExceptionType.cancel:
              errorDescription = "Request to API server was cancelled";
              break;
            case DioExceptionType.connectionTimeout:
              errorDescription = "Connection timeout with API server";
              break;
            case DioExceptionType.unknown:
              errorDescription =
              "Connection to API server failed due to internet connection";
              break;
            case DioExceptionType.receiveTimeout:
              errorDescription =
              "Receive timeout in connection with API server";
              break;
            case DioExceptionType.badResponse:
              switch (error.response!.statusCode) {
                case 429:
                  errorDescription =
                      "Too many requests. Please wait a moment and try again.";
                  break;
                case 404:
                case 500:
                case 503:
                  errorDescription = error.response!.statusMessage;
                  break;
                default:
                  final responseData = _normalizeData(error.response!.data);
                  if (responseData.isNotEmpty) {
                    final errorResponse = ErrorResponse.fromJson(responseData);
                    if (errorResponse.errors != null &&
                        errorResponse.errors!.isNotEmpty) {
                      errorDescription = errorResponse;
                    } else if (responseData['message'] != null &&
                        responseData['message'].toString().isNotEmpty) {
                      errorDescription = responseData['message'].toString();
                    } else {
                      errorDescription =
                          "Failed to load data - status code: ${error.response!.statusCode}";
                    }
                  } else {
                    errorDescription =
                        "Failed to load data - status code: ${error.response!.statusCode}";
                  }
              }
              break;
            case DioExceptionType.sendTimeout:
              errorDescription = "Send timeout with server";
              break;
            case DioExceptionType.badCertificate:
              errorDescription = "bad certificate";
              break;
            case DioExceptionType.connectionError:
              errorDescription = "connection error";
              break;
          }
        }
        // if (error is DioError) {
        //   switch (error.type) {
        //     case DioErrorType.cancel:
        //       errorDescription = "Request to API server was cancelled";
        //       break;
        //     case DioErrorType.connectTimeout:
        //       errorDescription = "Connection timeout with API server";
        //       break;
        //     case DioErrorType.other:
        //       errorDescription =
        //       "Connection to API server failed due to internet connection";
        //       break;
        //     case DioErrorType.receiveTimeout:
        //       errorDescription =
        //       "Receive timeout in connection with API server";
        //       break;
        //     case DioErrorType.response:
        //       switch (error.response!.statusCode) {
        //         case 404:
        //         case 500:
        //         case 503:
        //           errorDescription = error.response!.statusMessage;
        //           break;
        //         default:
        //           ErrorResponse errorResponse =
        //           ErrorResponse.fromJson(error.response!.data);
        //           if (errorResponse.errors != null &&
        //               errorResponse.errors!.isNotEmpty) {
        //             errorDescription = errorResponse;
        //           } else {
        //             errorDescription =
        //             "Failed to load data - status code: ${error.response!.statusCode}";
        //           }
        //       }
        //       break;
        //     case DioErrorType.sendTimeout:
        //       errorDescription = "Send timeout with server";
        //       break;
        //   }
        // }
        else {
          errorDescription = "Unexpected error occured";
        }
      } on FormatException catch (e) {
        errorDescription = e.toString();
      }
    } else {
      errorDescription = "is not a subtype of exception";
    }
    return errorDescription;
  }
}
