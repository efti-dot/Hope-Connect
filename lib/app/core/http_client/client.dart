// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings
import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:get/get.dart' as getx;
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../constants/api_class.dart';
import '../../routes/app_pages.dart';
import 'exception.dart';

class BaseApiClient {
  static const int timeOutDuration = 20;

  Future<dynamic> get({required String endPoint}) async {
    final uri = Uri.parse(ApiService.baseUrl + endPoint);

    try {
      log('\x1B[92m(get) requesting URL: $uri');
      final response = await http
          .get(uri, headers: await _setHeader())
          .timeout(const Duration(seconds: timeOutDuration));
      log('\x1B[95mResponse status code: ${response.statusCode}');

      return _processResponse(response);
    } catch (e) {
      return _handleException(e, uri.toString());
    }
  }

  Future<dynamic> post({required String endPoint, dynamic data}) async {
    final uri = Uri.parse(ApiService.baseUrl + endPoint);
    print('end point xxx: $uri');
    print('data point xxx: $data');
    try {
      log('\x1B[92m(post) requesting URL: $uri');
      print(data);

      final response = await http
          .post(uri, body: jsonEncode(data), headers: await _setHeader())
          .timeout(const Duration(seconds: timeOutDuration));
      print('Response body: ${response.body}');

      // ignore: prefer_adjacent_string_concatenation
      log(
        "\x1B[92m(post) requesting URL: $uri" +
            "\n" +
            "\x1B[95mResponse status code: ${response.statusCode.toString()}" +
            "\n" +
            jsonEncode(data) +
            "\n",
      );
      return _processResponse(response);
    } catch (e) {
      throw _handleException(e, uri.toString());
    }
  }

  Future<dynamic> patch({required String endPoint, dynamic data}) async {
    final uri = Uri.parse(ApiService.baseUrl + endPoint);

    try {
      log('\x1B[92m(post) requesting URL: $uri');
      print(data);

      final response = await http
          .patch(uri, body: jsonEncode(data), headers: await _setHeader())
          .timeout(const Duration(seconds: timeOutDuration));
      print('Response body: ${response.body}');

      // ignore: prefer_adjacent_string_concatenation
      log(
        "\x1B[92m(post) requesting URL: $uri" +
            "\n" +
            "\x1B[95mResponse status code: ${response.statusCode.toString()}" +
            "\n" +
            jsonEncode(data) +
            "\n",
      );
      return _processResponse(response);
    } catch (e) {
      throw _handleException(e, uri.toString());
    }
  }

  /// Send POST request
  /// [asForm] = true will send as application/x-www-form-urlencoded
  Future<dynamic> postMultipart({
    required String endPoint,
    required Map<String, String> fields,
    File? file, // optional, if you upload image
    String? fileFieldName, // e.g. "avatar" or "profile_pic"
  }) async {
    final uri = Uri.parse(ApiService.baseUrl + endPoint);

    try {
      log('\x1B[92m(post-multipart) requesting URL: $uri');
      print("Request Fields: $fields");

      var request = http.MultipartRequest('POST', uri);

      // Add headers (except content-type, http sets boundary itself)
      final headers = {'Accept': 'application/json'};
      request.headers.addAll(headers);

      // Add text fields
      request.fields.addAll(fields);

      // Add file if provided
      if (file != null && fileFieldName != null) {
        request.files.add(
          await http.MultipartFile.fromPath(fileFieldName, file.path),
        );
      }

      // Send request
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print('Response body: ${response.body}');
      log(
        "\x1B[92m(post-multipart) requesting URL: $uri\n"
            "\x1B[95mResponse status code: ${response.statusCode}\n"
            "$fields\n",
      );

      return _processResponse(response);
    } catch (e) {
      throw _handleException(e, uri.toString());
    }
  }

  /// Send PATCH request as multipart/form-data
  Future<dynamic> patchMultipart({
    required String endPoint,
    required Map<String, String> fields,
    File? file, // optional
    String? fileFieldName, // e.g. "profile_image"
  }) async {
    final uri = Uri.parse(ApiService.baseUrl + endPoint);

    final box = GetStorage();
    final token = box.read(ApiService.token);
    try {
      log('\x1B[92m(patch-multipart) requesting URL: $uri');
      print("Request Fields: $fields");

      var request = http.MultipartRequest('PATCH', uri);

      // Add headers (except content-type, http sets boundary itself)
      final headers = {
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };
      request.headers.addAll(headers);

      // Add text fields
      request.fields.addAll(fields);

      // Add file if provided
      if (file != null && fileFieldName != null) {
        request.files.add(
          await http.MultipartFile.fromPath(fileFieldName, file.path),
        );
      }

      // Send request
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print('Response body: ${response.body}');
      log(
        "\x1B[92m(patch-multipart) requesting URL: $uri\n"
            "\x1B[95mResponse status code: ${response.statusCode}\n"
            "$fields\n",
      );

      return _processResponse(response);
    } catch (e) {
      throw _handleException(e, uri.toString());
    }
  }

  /// Send PATCH request as multipart/form-data
  Future<dynamic> patchMultipartImages({
    required String endPoint,
    required Map<String, String> fields,
    List<File>? files,
    String fileFieldName = "files", // default
  }) async {
    final uri = Uri.parse(ApiService.baseUrl + endPoint);

    final box = GetStorage();
    final token = box.read(ApiService.token);

    try {
      log('\x1B[92m(patch-multipart) requesting URL: $uri');
      print("Request Fields: $fields");

      var request = http.MultipartRequest('PATCH', uri);

      // Headers
      final headers = {
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };
      request.headers.addAll(headers);

      // Fields
      request.fields.addAll(fields);

      // ✅ Attach multiple files
      if (files != null && files.isNotEmpty) {
        for (var file in files) {
          print("Attaching file: ${file.path}");
          request.files.add(
            await http.MultipartFile.fromPath(
              "${fileFieldName}[]", // ✅ array style (proof_image[])
              file.path,
            ),
          );
        }
      }

      // Send
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print('Response body: ${response.body}');
      log(
        "\x1B[92m(patch-multipart) URL: $uri\n"
            "\x1B[95mResponse status: ${response.statusCode}\n"
            "Fields: $fields\n"
            "Files: ${request.files.map((f) => f.filename).toList()}",
      );

      return _processResponse(response);
    } catch (e) {
      throw _handleException(e, uri.toString());
    }
  }

  Future<dynamic> delete({required String endPoint, dynamic data}) async {
    final uri = Uri.parse(ApiService.baseUrl + endPoint);
    final dataJson = json.encode(data);

    try {
      log('\x1B[92m(post) requesting URL: $uri');
      log(jsonEncode(data));
      final response = await http
          .delete(uri, body: dataJson, headers: await _setHeader())
          .timeout(const Duration(seconds: timeOutDuration));

      log('\x1B[95mResponse status code: ${response.statusCode}');
      return _processResponse(response);
    } catch (e) {
      throw _handleException(e, uri.toString());
    }
  }

  Future<Map<String, String>> _setHeader() async {
    //var token = GetStorage().read(ApiService.token);
    final box = GetStorage();
    var token = box.read(ApiService.token);

    if (token != null) {
      return {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };
    } else {
      return {'Content-Type': 'application/json', 'Accept': 'application/json'};
    }
  }

  Future<Map<String, String>> _setFormHeader() async {
    final box = GetStorage();
    var token = box.read(ApiService.token);

    if (token != null) {
      return {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };
    } else {
      return {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Accept': 'application/json',
      };
    }
  }

  dynamic _processResponse(http.Response response) {
    log("Response Body->\n${response.body}");
    switch (response.statusCode) {
      case 200:
        return json.decode(response.body);
      case 202:
        return json.decode(response.body);
      case 201:
        return json.decode(response.body);
      case 400:
        throw BadRequestException(jsonEncode(json.decode(response.body)));
      case 401:
      // 🔴 Handle unauthorized - auto logout
        log('\x1B[91m⚠️ 401 Unauthorized - Logging out user');
        _handleUnauthorized();
        throw UnAuthorizedException('Session expired. Please login again.');
      case 403:
        throw UnAuthorizedException(utf8.decode(response.bodyBytes));
      case 404:
        throw NotFoundException("404 Not Found!");
      case 422:
        throw BadRequestException('Bad Request');
      case 500:
        throw ServerException(
          'Server Error',
          // response.request!.url.toString(),
        );
      default:
        throw FetchDataException(
          'Data Fetching Error.\nError occurred with code : ${response.statusCode}',
        );
    }
  }

  /// Handle 401 Unauthorized - Clear tokens and redirect to login
  void _handleUnauthorized() {
    final box = GetStorage();

    // Clear all auth tokens
    box.remove('access');
    box.remove('refresh');

    // Show notification to user
    getx.Get.snackbar(
      "Session Expired",
      "Your session has expired. Please login again.",
      snackPosition: getx.SnackPosition.TOP,
      duration: const Duration(seconds: 3),
      backgroundColor: getx.Get.theme.colorScheme.error,
      colorText: getx.Get.theme.colorScheme.onError,
    );

    // Redirect to login page
    // Use a slight delay to ensure snackbar is shown
    Future.delayed(const Duration(milliseconds: 500), () {
      getx.Get.offAllNamed(Routes.AUTH);
    });
  }

  Exception _handleException(dynamic error, String url) {
    if (error is SocketException) {
      return FetchDataException('No Internet connection');
    } else if (error is TimeoutException) {
      return ApiNotRespondingException('API not responded in time');
    } else {
      throw error;
    }
  }
}