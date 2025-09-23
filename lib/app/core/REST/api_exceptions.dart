import 'package:dio/dio.dart';

class DioExceptions implements Exception {
  String message = "";

  DioExceptions.fromDioError(DioException dioException) {
    switch (dioException.type) {
      case DioExceptionType.cancel:
        message = "Request was cancelled";
        break;
      case DioExceptionType.connectionTimeout:
        message = "Connection timeout with server";
        break;
      case DioExceptionType.receiveTimeout:
        message = "Receive timeout in connection with server";
        break;
      case DioExceptionType.badResponse:
        message = _handleError(
          dioException.response?.statusCode ?? 0,
          dioException.response?.data,
        );
        break;
      case DioExceptionType.sendTimeout:
        message = "Send timeout in connection with server";
        break;
      case DioExceptionType.unknown:
        message = "Connection problem occurred";
        break;
      default:
        message = "Something went wrong";
        break;
    }
  }

  String _handleError(int statusCode, dynamic error) {
    switch (statusCode) {
      case 400:
        return error['error'] ?? error["message"] ?? "Bad request";
      case 404:
        return error['error'] ?? error["message"] ?? "URL not found";
      case 500:
        return error['error'] ?? error["message"] ?? "Internal server error";
      default:
        return error['error'] ?? error["message"] ?? "Something went wrong";
    }
  }

  @override
  String toString() => message;
}
