import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class DataService {
  // Base URL for the shop backend
  String baseURL = 'http://10.220.133.95:3101'; // For same network (physical device/emulator)
  // String baseURL = 'http://localhost:3101'; // For local development (web/desktop)
  // String baseURL = 'http://10.0.2.2:3101'; // For Android emulator (localhost)
  // String baseURL = 'YOUR_PRODUCTION_URL'; // For production

  String authToken = '';
  var response;

  Future<Response?> genericDioGetCall(String api) async {
    print(baseURL + '$api');
    await getToken().then((String? token) async {
      var _dio = Dio(BaseOptions(baseUrl: baseURL, headers: {"Authorization": "$token", "Content-Type": "accept: */*"}));

      try {
        // print("111111111111111111111111111111111111111111111111111111111111111111111");
        response = await _dio.get(baseURL + '$api');
        print(response);

        // print("111111111111111111111111111111111111111111111111111111111111111111111");
      } on DioError catch (e) {
        if (e.response != null) {
          showToast(e.response?.data['message']);
        } else {
          showToast((e.message!));
        }

        response = e.response;
      }
    });
    print(baseURL + '$api' + ' Status_Code: ${response?.statusCode}');
    return response;
  }

  Future<Response?> genericDioPostCall(String api, {var data}) async {
    print(baseURL + '$api' + ' data: ${data}');
    // Don't require token for auth endpoints
    if (api.contains('auth/signup')) {
    } else if (api.contains('auth/login')) {
    } else if (api.contains('auth/isEmailExists')) {
    }
    // else if(api.contains('auth/verifyEmail')){
    //   await getTokenForVerifyOtp().then((String? token) {
    //     authToken = token!;
    //   });
    // }
    else {
      await getToken().then((String? token) {
        authToken = token!;
        print('🔑 Token retrieved for $api: ${token != null && token.isNotEmpty ? "Token exists (${token.substring(0, 20)}...)" : "NO TOKEN"}');
      });
    }

    // Ensure proper Bearer format (remove duplicate if exists)
    String headerValue = authToken;
    if (authToken.startsWith('Bearer ')) {
      headerValue = authToken; // Already has Bearer
    } else if (authToken.isNotEmpty) {
      headerValue = 'Bearer $authToken'; // Add Bearer prefix
    }

    print('🔐 Authorization header: ${headerValue.isNotEmpty ? "${headerValue.substring(0, 20)}..." : "NULL/EMPTY"}');

    var _dio = Dio(
      BaseOptions(
        baseUrl: baseURL,
        headers: {"Authorization": headerValue, "Content-Type": "application/json"},
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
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
    await getToken().then((String? token) {
      authToken = token!;
      print('🔑 Token retrieved for $api: ${token != null && token.isNotEmpty ? "Token exists (${token.substring(0, 20)}...)" : "NO TOKEN"}');
    });

    // Ensure proper Bearer format (remove duplicate if exists)
    String headerValue = authToken;
    if (authToken.startsWith('Bearer ')) {
      headerValue = authToken; // Already has Bearer
    } else if (authToken.isNotEmpty) {
      headerValue = 'Bearer $authToken'; // Add Bearer prefix
    }

    print('🔐 Authorization header: ${headerValue.isNotEmpty ? "${headerValue.substring(0, 20)}..." : "NULL/EMPTY"}');

    var _dio = Dio(
      BaseOptions(
        baseUrl: baseURL,
        headers: {"Authorization": headerValue, "Content-Type": "application/json"},
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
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

  Future<Response> uploadImage({required String api, required File file}) async {
    String fileName = file.path.split('/').last;
    FormData formData = FormData.fromMap({"file": await MultipartFile.fromFile(file.path, filename: fileName)});
    await getToken().then((String? token) {
      authToken = token!;
    });
    var _dio = Dio(BaseOptions(baseUrl: baseURL, headers: {"Authorization": "${authToken}", "Content-Type": "application/json"}));
    var response;
    try {
      response = await _dio.post(api, data: formData);

      print("---------------------${response}---------------------=>>>");
    } on DioError catch (e) {
      if (e.response != null) {
        print("------------------err------------------------=>>>");

        showToast(e.response?.data['message']);
      } else {
        showToast(e.message!);
      }
      response = e.response;
    }

    return response;
  }

  uploadIMAGES(String api, File front_proof, File back_proof, String documentNumber, bool isAddressImage) async {
    var res = '';
    String frontFileName = front_proof.path.split('/').last;
    String backFileName = back_proof.path.split('/').last;
    print('frontFileName ${frontFileName}');
    print('backFileName ${backFileName}');
    await getToken().then((String? token) {
      authToken = token!;
    });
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
    await getToken().then((String? token) {
      authToken = token!;
      print('🔑 Token retrieved for $api: ${token != null && token.isNotEmpty ? "Token exists (${token.substring(0, 20)}...)" : "NO TOKEN"}');
    });

    // Ensure proper Bearer format (remove duplicate if exists)
    String headerValue = authToken;
    if (authToken.startsWith('Bearer ')) {
      headerValue = authToken; // Already has Bearer
    } else if (authToken.isNotEmpty) {
      headerValue = 'Bearer $authToken'; // Add Bearer prefix
    }

    print('🔐 Authorization header: ${headerValue.isNotEmpty ? "${headerValue.substring(0, 20)}..." : "NULL/EMPTY"}');

    var _dio = Dio(
      BaseOptions(
        baseUrl: baseURL,
        headers: {"Authorization": headerValue, "Content-Type": "application/json"},
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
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
    await getToken().then((String? token) {
      authToken = token!;
      print('🔑 Token retrieved for DELETE $api: ${token != null && token.isNotEmpty ? "Token exists (${token.substring(0, 20)}...)" : "NO TOKEN"}');
    });

    print('🔐 Authorization header: ${authToken != null && authToken.isNotEmpty ? "${authToken.substring(0, 20)}..." : "NULL/EMPTY"}');

    var _dio = Dio(
      BaseOptions(
        baseUrl: baseURL,
        headers: {"Authorization": "${authToken}", "Content-Type": "application/json"},
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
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
