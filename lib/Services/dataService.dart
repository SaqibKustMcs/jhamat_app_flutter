import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../Constants/api_constants.dart';

class DataService {
  // Base URL for the shop backend - now using centralized ApiConstants
  String baseURL = ApiConstants.baseUrl;

  String authToken = '';
  var response;

  Future<Response?> genericDioGetCall(String api, {Map<String, dynamic>? queryParameters}) async {
    // Build URL with query parameters
    String fullUrl = api;
    if (queryParameters != null && queryParameters.isNotEmpty) {
      final queryString = queryParameters.entries
          .where((e) => e.value != null)
          .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value.toString())}')
          .join('&');
      fullUrl = queryString.isNotEmpty ? '$api?$queryString' : api;
    }
    
    print(baseURL + fullUrl);
    await getToken().then((String? token) async {
      var _dio = Dio(BaseOptions(baseUrl: baseURL, headers: {"Authorization": "$token", "Content-Type": "accept: */*"}));

      try {
        response = await _dio.get(baseURL + fullUrl);
        print(response);
      } on DioError catch (e) {
        if (e.response != null) {
          showToast(e.response?.data['message']);
        } else {
          showToast((e.message!));
        }

        response = e.response;
      }
    });
    print(baseURL + fullUrl + ' Status_Code: ${response?.statusCode}');
    return response;
  }

  Future<Response?> genericDioPostCall(String api, {var data}) async {
    print(baseURL + '$api' + ' data: ${data}');

    String headerValue = '';

    // Don't require token for auth endpoints
    if (api.contains('auth/signup') ||
        api.contains('auth/login') ||
        api.contains('auth/login-2fa') ||
        api.contains('auth/isEmailExists') ||
        api.contains('auth/verifyEmail')) {
      // No token needed for these endpoints (avoid sending a stale JWT)
      headerValue = '';
    }
    // else if(api.contains('auth/verifyEmail')){
    //   await getTokenForVerifyOtp().then((String? token) {
    //     authToken = token!;
    //   });
    // }
    else {
      // Get token for authenticated endpoints
      String? token = await getToken();
      if (token != null && token.isNotEmpty) {
        authToken = token;
        // Ensure proper Bearer format
        if (token.startsWith('Bearer ')) {
          headerValue = token;
        } else {
          headerValue = 'Bearer $token';
        }
        print('🔑 Token retrieved for $api: Token exists (${token.substring(0, 20)}...)');
      } else {
        authToken = '';
        headerValue = '';
        print('🔑 No token available for $api');
      }
    }

    print('🔐 Authorization header: ${headerValue.isNotEmpty ? "${headerValue.substring(0, headerValue.length > 20 ? 20 : headerValue.length)}..." : "NULL/EMPTY"}');

    // Create headers conditionally
    Map<String, String> headers = {"Content-Type": "application/json"};
    if (headerValue.isNotEmpty) {
      headers["Authorization"] = headerValue;
    }

    var _dio = Dio(
      BaseOptions(
        baseUrl: baseURL,
        headers: headers,
        connectTimeout: const Duration(seconds: 60), // Increased timeout
        receiveTimeout: const Duration(seconds: 60), // Increased timeout
      ),
    );

    var response;
    print(baseURL + '$api' + ' data: ${data}');

    try {
      response = await _dio.post(api, data: data);
      print(baseURL + '$api' + ' Status_Code: ${response.statusCode}');
    } on DioException catch (e) {
      print('DioException: ${e.message}');

      if (e.response != null) {
        response = e.response;

        // Log full error response for debugging
        print('❌ Error Response Status: ${e.response!.statusCode}');
        print('❌ Error Response Data: ${e.response!.data}');

        // Get error message
        var errorMessage = '';
        if (e.response!.data is Map && e.response!.data['message'] != null) {
          var messageData = e.response!.data['message'];
          if (messageData is String) {
            errorMessage = messageData;
          } else if (messageData is List) {
            // Handle array of error messages
            errorMessage = messageData.join(', ');
          }
        } else if (e.response!.data is String) {
          errorMessage = e.response!.data;
        }

        // Show toast for errors (skip specific messages)
        if (errorMessage.isNotEmpty && !errorMessage.contains('User account is already linked with')) {
          showToast(errorMessage);
        }
      } else {
        // Network errors
        response = null;
        if (e.type == DioExceptionType.connectionTimeout) {
          showToast('Connection timeout. Please check your internet.');
        } else if (e.type == DioExceptionType.receiveTimeout) {
          showToast('Server is taking too long to respond.');
        } else if (e.type == DioExceptionType.connectionError) {
          showToast('No internet connection.');
        } else if (e.message != null && !e.message!.contains('User account is already linked with')) {
          showToast(e.message!);
        }
      }
    } catch (e) {
      print('Unknown error: $e');
      showToast('An unexpected error occurred');
      response = null;
    }

    if (response != null) {
      print(baseURL + '$api' + ' Status_Code: ${response.statusCode}');
    }
    return response;
  }

  Future<Response?> genericDioPutCall(String api, {var data}) async {
    print(baseURL + '$api' + ' data: ${data}');

    // Get token for authenticated endpoints
    String? token = await getToken();
    String headerValue = '';

    if (token != null && token.isNotEmpty) {
      authToken = token;
      // Ensure proper Bearer format
      if (token.startsWith('Bearer ')) {
        headerValue = token;
      } else {
        headerValue = 'Bearer $token';
      }
      print('🔑 Token retrieved for $api: Token exists (${token.substring(0, 20)}...)');
    } else {
      authToken = '';
      headerValue = '';
      print('🔑 No token available for $api');
    }

    print('🔐 Authorization header: ${headerValue.isNotEmpty ? "${headerValue.substring(0, headerValue.length > 20 ? 20 : headerValue.length)}..." : "NULL/EMPTY"}');

    // Create headers conditionally
    Map<String, String> headers = {"Content-Type": "application/json"};
    if (headerValue.isNotEmpty) {
      headers["Authorization"] = headerValue;
    }

    var _dio = Dio(
      BaseOptions(
        baseUrl: baseURL,
        headers: headers,
        connectTimeout: const Duration(seconds: 60), // Increased timeout
        receiveTimeout: const Duration(seconds: 60), // Increased timeout
      ),
    );

    var response;
    print(baseURL + '$api' + ' data: ${data}');

    try {
      response = await _dio.put(baseURL + '$api', data: data);
      print(response);
    } on DioException catch (e) {
      print('DioException: $e');

      if (e.response != null) {
        response = e.response;

        // Get error message
        var errorMessage = '';
        if (e.response!.data is Map && e.response!.data['message'] != null) {
          var messageData = e.response!.data['message'];
          if (messageData is String) {
            errorMessage = messageData;
          } else if (messageData is List) {
            // Handle array of error messages
            errorMessage = messageData.join(', ');
          }
        } else if (e.response!.data is String) {
          errorMessage = e.response!.data;
        }

        // Show toast for errors
        if (errorMessage.isNotEmpty) {
          showToast(errorMessage);
        }
      } else {
        // Network errors
        response = null;
        if (e.type == DioExceptionType.connectionTimeout) {
          showToast('Connection timeout. Please check your internet.');
        } else if (e.type == DioExceptionType.receiveTimeout) {
          showToast('Server is taking too long to respond.');
        } else if (e.type == DioExceptionType.connectionError) {
          showToast('No internet connection.');
        } else if (e.message != null) {
          showToast(e.message!);
        }
      }
    } catch (e) {
      print('Unknown error: $e');
      showToast('An unexpected error occurred');
      response = null;
    }

    if (response != null) {
      print(baseURL + '$api' + ' Status_Code: ${response.statusCode}');
    }
    return response;
  }

  Future<Response?> uploadImage({required String api, required File file}) async {
    String fileName = file.path.split('/').last;
    print("📁 Uploading file: $fileName from path: ${file.path}");
    print("🔗 Upload endpoint: $baseURL$api");

    // Check if file exists
    if (!await file.exists()) {
      print("❌ File does not exist: ${file.path}");
      return Response(
        requestOptions: RequestOptions(path: api),
        statusCode: 400,
        data: {'error': 'File does not exist'},
      );
    }

    FormData formData = FormData.fromMap({"file": await MultipartFile.fromFile(file.path, filename: fileName)});

    // Get token safely
    String? token = await getToken();
    if (token == null || token.isEmpty) {
      print('❌ No authentication token available for upload');
      showToast('Authentication required. Please login again.');
      // Return a response that indicates the error
      return Response(
        requestOptions: RequestOptions(path: api),
        statusCode: 401,
        data: {'error': 'No authentication token'},
      );
    }
    authToken = token;

    // Ensure proper Bearer format
    String headerValue;
    if (token.startsWith('Bearer ')) {
      headerValue = token;
    } else {
      headerValue = 'Bearer $token';
    }

    print('🔑 Token retrieved for upload: Token exists (${token.substring(0, token.length > 20 ? 20 : token.length)}...)');

    // Fix headers for file upload - don't set Content-Type, let Dio handle multipart boundaries
    var _dio = Dio(
      BaseOptions(baseUrl: baseURL, headers: {"Authorization": headerValue}, connectTimeout: const Duration(seconds: 60), receiveTimeout: const Duration(seconds: 60)),
    );

    Response? response;
    try {
      print("🚀 Starting upload request to: $baseURL$api");
      print("📦 FormData size: ${formData.fields.length} fields, ${formData.files.length} files");
      print("🔐 Using Authorization header: ${headerValue.substring(0, headerValue.length > 30 ? 30 : headerValue.length)}...");

      response = await _dio.post(api, data: formData);
      print("✅ Upload successful: ${response.statusCode}");
      print("📁 Response data: ${response.data}");
    } on DioException catch (e) {
      print("❌ Upload error: ${e.message}");
      print("❌ Upload error type: ${e.type}");
      print("❌ Upload error response: ${e.response}");

      if (e.response != null) {
        print("❌ Error response status: ${e.response?.statusCode}");
        print("❌ Error response data: ${e.response?.data}");
        final message = e.response?.data is Map && e.response?.data['message'] != null
            ? e.response?.data['message'].toString() ?? 'Upload failed'
            : 'Upload failed with status ${e.response?.statusCode}';
        showToast(message);
        response = e.response;
      } else {
        // More detailed error message based on error type
        String message = 'Upload failed due to network error';
        if (e.type == DioExceptionType.connectionTimeout) {
          message = 'Connection timeout during upload';
        } else if (e.type == DioExceptionType.receiveTimeout) {
          message = 'Server timeout during upload';
        } else if (e.type == DioExceptionType.connectionError) {
          message = 'No internet connection for upload';
        } else if (e.message != null && e.message!.isNotEmpty) {
          message = e.message!;
        }

        print("❌ Network error details: $message");
        showToast(message);

        // Create an error response
        response = Response(
          requestOptions: RequestOptions(path: api),
          statusCode: e.response?.statusCode ?? 500,
          data: {'error': message},
        );
      }
    } catch (e) {
      print("❌ Unexpected error during upload: $e");
      showToast('Unexpected error occurred during upload');
      response = Response(
        requestOptions: RequestOptions(path: api),
        statusCode: 500,
        data: {'error': 'Unexpected error: $e'},
      );
    }

    return response;
  }

  uploadIMAGES(String api, File front_proof, File back_proof, String documentNumber, bool isAddressImage) async {
    var res = '';
    String frontFileName = front_proof.path.split('/').last;
    String backFileName = back_proof.path.split('/').last;
    print('frontFileName ${frontFileName}');
    print('backFileName ${backFileName}');
    String? token = await getToken();
    if (token == null || token.isEmpty) {
      print('❌ No authentication token available for uploadIMAGES');
      showToast('Authentication required. Please login again.');
      return 'ERROR: No auth token';
    }
    authToken = token;
    var headers = {'accept': '*/*', 'Authorization': '$authToken'};
    var request = http.MultipartRequest('POST', Uri.parse('${baseURL}${api}'));
    if (isAddressImage == false) {
      request.fields.addAll({'documentNumber': '$documentNumber'});
      request.files.add(await http.MultipartFile.fromPath("front_proof", front_proof.path, filename: frontFileName));
      request.files.add(await http.MultipartFile.fromPath("back_proof", back_proof.path, filename: frontFileName));
    } else {
      request.files.add(await http.MultipartFile.fromPath("address_proof", front_proof.path, filename: frontFileName));
    }

    request.headers.addAll(headers);

    http.StreamedResponse response = await request.send();

    if (response.statusCode <= 201) {
      print(await response.stream.bytesToString());
      res = 'OK';
    } else {
      print(response.reasonPhrase);
      if (response.statusCode >= 400) {
        showToast(response.reasonPhrase ?? '');
      }
    }
    print(' data RES $res');
    return res;
  }

  Future<Response?> genericDioPatchCall(String api, {var data}) async {
    print(baseURL + '$api' + ' data: ${data}');

    // Get token for authenticated endpoints
    String? token = await getToken();
    String headerValue = '';

    if (token != null && token.isNotEmpty) {
      authToken = token;
      // Ensure proper Bearer format
      if (token.startsWith('Bearer ')) {
        headerValue = token;
      } else {
        headerValue = 'Bearer $token';
      }
      print('🔑 Token retrieved for $api: Token exists (${token.substring(0, 20)}...)');
    } else {
      authToken = '';
      headerValue = '';
      print('🔑 No token available for $api');
    }

    print('🔐 Authorization header: ${headerValue.isNotEmpty ? "${headerValue.substring(0, headerValue.length > 20 ? 20 : headerValue.length)}..." : "NULL/EMPTY"}');

    // Create headers conditionally
    Map<String, String> headers = {"Content-Type": "application/json"};
    if (headerValue.isNotEmpty) {
      headers["Authorization"] = headerValue;
    }

    var _dio = Dio(
      BaseOptions(
        baseUrl: baseURL,
        headers: headers,
        connectTimeout: const Duration(seconds: 60), // Increased timeout
        receiveTimeout: const Duration(seconds: 60), // Increased timeout
      ),
    );

    var response;
    print(baseURL + '$api' + ' data: ${data}');

    try {
      response = await _dio.patch(baseURL + '$api', data: data);
      print(response);
    } on DioException catch (e) {
      print('DioException: $e');

      if (e.response != null) {
        response = e.response;

        // Get error message
        var errorMessage = '';
        if (e.response!.data is Map && e.response!.data['message'] != null) {
          var messageData = e.response!.data['message'];
          if (messageData is String) {
            errorMessage = messageData;
          } else if (messageData is List) {
            // Handle array of error messages
            errorMessage = messageData.join(', ');
          }
        } else if (e.response!.data is String) {
          errorMessage = e.response!.data;
        }

        // Show toast for errors
        if (errorMessage.isNotEmpty) {
          showToast(errorMessage);
        }
      } else {
        // Network errors
        response = null;
        if (e.type == DioExceptionType.connectionTimeout) {
          showToast('Connection timeout. Please check your internet.');
        } else if (e.type == DioExceptionType.receiveTimeout) {
          showToast('Server is taking too long to respond.');
        } else if (e.type == DioExceptionType.connectionError) {
          showToast('No internet connection.');
        } else if (e.message != null) {
          showToast(e.message!);
        }
      }
    } catch (e) {
      print('Unknown error: $e');
      showToast('An unexpected error occurred');
      response = null;
    }

    if (response != null) {
      print(baseURL + '$api' + ' Status_Code: ${response.statusCode}');
    }
    return response;
  }

  Future<Response?> genericDioDeleteCall(String api) async {
    print(baseURL + '$api');

    // Get token for authenticated endpoints
    String? token = await getToken();
    String headerValue = '';

    if (token != null && token.isNotEmpty) {
      authToken = token;
      // Ensure proper Bearer format
      if (token.startsWith('Bearer ')) {
        headerValue = token;
      } else {
        headerValue = 'Bearer $token';
      }
      print('🔑 Token retrieved for DELETE $api: Token exists (${token.substring(0, 20)}...)');
    } else {
      authToken = '';
      headerValue = '';
      print('🔑 No token available for DELETE $api');
    }

    print('🔐 Authorization header: ${headerValue.isNotEmpty ? "${headerValue.substring(0, headerValue.length > 20 ? 20 : headerValue.length)}..." : "NULL/EMPTY"}');

    // Create headers conditionally
    Map<String, String> headers = {"Content-Type": "application/json"};
    if (headerValue.isNotEmpty) {
      headers["Authorization"] = headerValue;
    }

    var _dio = Dio(
      BaseOptions(
        baseUrl: baseURL,
        headers: headers,
        connectTimeout: const Duration(seconds: 60), // Increased timeout
        receiveTimeout: const Duration(seconds: 60), // Increased timeout
      ),
    );

    var response;
    print(baseURL + '$api');

    try {
      response = await _dio.delete(baseURL + '$api');
      print(response);
    } on DioException catch (e) {
      print('DioException: $e');

      if (e.response != null) {
        response = e.response;

        // Get error message
        var errorMessage = '';
        if (e.response!.data is Map && e.response!.data['message'] != null) {
          errorMessage = e.response!.data['message'];
        } else if (e.response!.data is String) {
          errorMessage = e.response!.data;
        }

        // Show toast for errors
        if (errorMessage.isNotEmpty) {
          showToast(errorMessage);
        }
      } else {
        // Network errors
        response = null;
        if (e.type == DioExceptionType.connectionTimeout) {
          showToast('Connection timeout. Please check your internet.');
        } else if (e.type == DioExceptionType.receiveTimeout) {
          showToast('Server is taking too long to respond.');
        } else if (e.type == DioExceptionType.connectionError) {
          showToast('No internet connection.');
        } else if (e.message != null) {
          showToast(e.message!);
        }
      }
    } catch (e) {
      print('Unknown error: $e');
      showToast('An unexpected error occurred');
      response = null;
    }

    if (response != null) {
      print(baseURL + '$api' + ' Status_Code: ${response.statusCode}');
    }
    return response;
  }
}

Future<String?> getToken() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  return prefs.getString('jwtToken') != null ? prefs.getString('jwtToken') : '';
}

Future<String?> getTokenForVerifyOtp() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  return prefs.getString('authTokenForReset') != null ? prefs.getString('authTokenForReset') : '';
}

showToast(String message) {
  if (message.contains('SocketException')) {
    message = 'Server is temporary busy!';
  }

  if (message.contains('KYC not yet done!')) {
  } else {
    Fluttertoast.showToast(
      msg: "$message",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.CENTER,
      timeInSecForIosWeb: 1,
      backgroundColor: Colors.black,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }
}
