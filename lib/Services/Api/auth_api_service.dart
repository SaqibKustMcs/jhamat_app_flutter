import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Constants/api_constants.dart';
import '../dataService.dart';
import '../../Models/Auth/user_model.dart';

/// AuthApiService - Handles all authentication API calls and business logic
/// Pattern: Controller -> AuthApiService -> DataService
class AuthApiService {
  /// Signup a new user
  Future<String> signup({required String email, required String password}) async {
    var res = "";

    var data = {"email": email, "password": password};

    print("Signup data: $data");

    await DataService()
        .genericDioPostCall('/auth/signup', data: data)
        .then((value) {
          if (value != null && value.data != null) {
            if (value.statusCode != null && value.statusCode! <= 201) {
              print('Signup Successful');
              res = "OK";
              // Store email for verification
              _saveEmailForVerification(email);
            }
          }
        })
        .catchError((err) {
          print('Signup Service Error: $err');
        });

    return res;
  }

  /// Save email for verification step
  Future<void> _saveEmailForVerification(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pending_verification_email', email);
  }

  /// Check if email exists
  Future<String> checkEmailExists({required String email}) async {
    var res = "";

    var data = {"email": email};

    print("Check email data: $data");

    await DataService()
        .genericDioPostCall('/auth/isEmailExists', data: data)
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('Email check successful');
            res = "OK";
          }
        })
        .catchError((err) {
          print('Check Email Service Error: $err');
        });

    return res;
  }

  /// Verify Email (Signup OTP verification)
  Future<String> verifyEmail({
    required String email,
    required String otp,
    Map<String, dynamic>? deviceInfo,
  }) async {
    var res = "";

    var data = <String, dynamic>{"email": email, "otp": otp};
    if (deviceInfo != null) {
      final safe = Map<String, dynamic>.from(deviceInfo);
      safe.remove('email');
      safe.remove('otp');
      data.addAll(safe);
    }

    print("Verify Email data: $data");

    try {
      final value =
          await DataService().genericDioPostCall('/auth/verifyEmail', data: data);
      if (value != null && value.statusCode != null && value.statusCode! <= 201) {
        print('Email Verified Successfully');
        res = "OK";

        // Save token if available ({ token: { access_token: "Bearer ..." } })
        if (value.data != null && value.data['token'] != null) {
          final t = value.data['token'];
          if (t is Map && t['access_token'] != null) {
            await _saveToken(t['access_token'] as String);
          } else if (t is String) {
            await _saveToken(t);
          }
        }

        // Save user data if available (backend might return user data)
        if (value.data != null && value.data['user'] != null) {
          await _saveUserData(value.data['user']);
        }

        // Clear saved email after verification
        await _clearSavedEmail();
      }
    } catch (err) {
      print('Verify Email Service Error: $err');
    }

    return res;
  }

  /// Resend OTP
  Future<String> resendOtp({required String email}) async {
    var res = "";

    var data = {"email": email};

    print("Resend OTP data: $data");

    await DataService()
        .genericDioPostCall('/auth/resendOtp', data: data)
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('OTP Resent Successfully');
            res = "OK";
          }
        })
        .catchError((err) {
          print('Resend OTP Service Error: $err');
        });

    return res;
  }

  /// Get saved email for verification
  Future<String?> getSavedEmailForVerification() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('pending_verification_email');
  }

  /// Clear saved email after successful verification
  Future<void> _clearSavedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('pending_verification_email');
  }

  /// Login
  Future<Map<String, dynamic>> login({
    required String email, 
    required String password,
    Map<String, dynamic>? deviceInfo,
  }) async {
    print('🔵 SIMPLE LOGIN API CALLED');
    print('📧 Email parameter: $email');
    print('🔑 Password parameter: ${password.isNotEmpty ? "***" : "EMPTY"}');
    print('📱 Device info received: ${deviceInfo != null ? "YES" : "NO"}');
    
    // Validate email and password are provided
    if (email.isEmpty) {
      print('❌ ERROR: Email is empty!');
      return {
        'status': 'ERROR',
        'message': 'Email is required',
      };
    }
    
    if (password.isEmpty) {
      print('❌ ERROR: Password is empty!');
      return {
        'status': 'ERROR',
        'message': 'Password is required',
      };
    }
    
    // Create data map with email and password first
    Map<String, dynamic> data = {
      "email": email.trim(), 
      "password": password,
    };

    // Add device info if provided (but don't overwrite email/password)
    if (deviceInfo != null) {
      print('📱 Device info being sent: $deviceInfo');
      // Remove any conflicting keys from deviceInfo before merging
      final safeDeviceInfo = Map<String, dynamic>.from(deviceInfo);
      safeDeviceInfo.remove('email');
      safeDeviceInfo.remove('password');
      data.addAll(safeDeviceInfo);
    } else {
      print('⚠️ No device info to send');
    }

    print("📦 Login data keys: ${data.keys.toList()}");
    print("📦 Login data email value: ${data['email']}");
    print("📦 Login data password present: ${data['password'] != null}");
    print("📦 Full login data: $data");

    try {
      final value = await DataService()
          .genericDioPostCall('/auth/login', data: data);
      
      if (value != null && value.statusCode != null && value.statusCode! <= 201) {
        final responseData = value.data;
        
        // Check if 2FA is required
        if (responseData['requires2FA'] == true) {
          print('⚠️ 2FA verification required');
          return {
            'status': '2FA_REQUIRED',
            'message': responseData['message'] ?? '2FA verification required',
          };
        }
        
        // Check if login was successful
        if (responseData['success'] == true || responseData['token'] != null) {
          print('✅ Login Successful');
          
          // Save token if available (must complete before register-fcm-token runs)
          if (responseData['token'] != null && responseData['token']['access_token'] != null) {
            await _saveToken(responseData['token']['access_token']);
          }

          // Save user data if available
          if (responseData['user'] != null) {
            await _saveUserData(responseData['user']);
          }
          
          return {
            'status': 'OK',
            'message': 'Login successful',
          };
        }
      }
      
      return {
        'status': 'ERROR',
        'message': 'Login failed',
      };
    } catch (err) {
      print('Login Service Error: $err');
      return {
        'status': 'ERROR',
        'message': 'Login failed: $err',
      };
    }
  }

  /// Save JWT token
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwtToken', token);
  }

  /// Persists FCM on the user after JWT is available (login/verify or token refresh).
  Future<void> registerFcmToken({
    required String deviceId,
    required String fcmToken,
    String appId = ApiConstants.fcmAppId,
  }) async {
    try {
      await DataService().genericDioPostCall(
        '/auth/register-fcm-token',
        data: {
          'deviceId': deviceId,
          'fcmToken': fcmToken,
          'appId': appId,
        },
      );
    } catch (e) {
      print('registerFcmToken error: $e');
    }
  }

  /// Forgot Password - Step 1: Send OTP to email
  Future<String> forgotPassword({required String email}) async {
    var res = "";

    var data = {"email": email};

    print("Forgot Password data: $data");

    await DataService()
        .genericDioPostCall('/auth/forgotPassword', data: data)
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('Forgot password OTP sent to email');
            res = "OK";
            // Save email for verification step
            _saveEmailForVerification(email);
          }
        })
        .catchError((err) {
          print('Forgot Password Service Error: $err');
        });

    return res;
  }

  /// Verify OTP for Forgot Password - Step 2: Verify the OTP
  Future<String> verifyOtpForForgotPassword({required String email, required String otp}) async {
    var res = "";

    var data = {"email": email, "otp": otp};

    print("Verify OTP for Forgot Password data: $data");

    await DataService()
        .genericDioPostCall('/auth/verifyOtpForForgotPassword', data: data)
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ OTP verified successfully for forgot password');
            res = "OK";

            // Save the special reset password token
            if (value.data != null && value.data['token']['access_token'] != null) {
              final token = value.data['token']['access_token'];
              print('🔑 Saving reset password token: ${token.substring(0, 20)}...');
              _saveToken(token);
              print('✅ Reset password token saved successfully');
            } else {
              print('❌ ERROR: No token in response!');
            }
          }
        })
        .catchError((err) {
          print('Verify OTP for Forgot Password Service Error: $err');
        });

    return res;
  }

  /// Reset Password - Step 3: Set new password
  Future<String> resetPassword({required String newPassword}) async {
    var res = "";

    // Backend only expects password, user info comes from JWT token
    var data = {"password": newPassword};

    print("Reset Password data: $data");

    await DataService()
        .genericDioPostCall('/auth/resetPassword', data: data)
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('Password reset successful');
            res = "OK";
            // Clear saved email and token after successful reset
            _clearSavedEmail();
            clearToken();
          }
        })
        .catchError((err) {
          print('Reset Password Service Error: $err');
        });

    return res;
  }

  /// Get logged in users
  Future<List<UserModel>> getLoggedInUsers() async {
    List<UserModel> users = [];

    try {
      print("Fetching logged in users...");

      await DataService()
          .genericDioGetCall('/auth/getLoggedInUsers')
          .then((value) {
            if (value != null && value.statusCode != null && value.statusCode! <= 201) {
              print('Logged in users fetched successfully');

              if (value.data != null && value.data['users'] != null) {
                final List<dynamic> usersData = value.data['users'];
                users = usersData.map((userData) => UserModel.fromJson(userData)).toList();
                print('Found ${users.length} logged in users');
              }
            }
          })
          .catchError((err) {
            print('Get Logged In Users Service Error: $err');
          });
    } catch (e) {
      print('Exception in getLoggedInUsers: $e');
    }

    return users;
  }

  /// Get saved token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwtToken');
  }

  /// Clear token (logout). Notifies backend to drop this device + FCM registration first.
  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString('jwtToken');
    if (existing != null && existing.isNotEmpty) {
      try {
        await DataService().genericDioPostCall('/auth/logout', data: <String, dynamic>{});
      } catch (e) {
        print('Logout API (clear FCM/device): $e');
      }
    }
    await prefs.remove('jwtToken');
    await prefs.remove('userData'); // Also clear user data on logout
    await prefs.remove('userId'); // Also clear user ID on logout
  }

  /// Save user data
  Future<void> _saveUserData(Map<String, dynamic> userData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = jsonEncode(userData);
      await prefs.setString('userData', userJson);
      
      // Also save user ID separately for easy access
      if (userData['_id'] != null) {
        await prefs.setString('userId', userData['_id']);
      } else if (userData['id'] != null) {
        await prefs.setString('userId', userData['id']);
      }
      
      print('User data saved successfully');
    } catch (e) {
      print('Error saving user data: $e');
    }
  }

  /// Get saved user data
  Future<UserModel?> getUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('userData');
      if (userJson != null) {
        final userData = jsonDecode(userJson);
        return UserModel.fromJson(userData);
      }
      return null;
    } catch (e) {
      print('Error getting user data: $e');
      return null;
    }
  }

  /// Update user data
  Future<void> updateUserData(UserModel user) async {
    await _saveUserData(user.toJson());
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    final user = await getUserData();
    return token != null && token.isNotEmpty && user != null;
  }

  /// Update user profile
  Future<String> updateProfile({
    required String fullName,
    required String phoneNumber,
    required String village,
    required String country,
    required String homeAddress,
    String? profilePic,
    required String zipcode,
  }) async {
    var res = "";

    var data = {
      "fullName": fullName,
      "phoneNumber": phoneNumber,
      "village": village,
      "country": country,
      "homeAddress": homeAddress,
      if (profilePic != null && profilePic.isNotEmpty) "profilePic": profilePic,
      "zipcode": zipcode,
    };

    print("Update Profile data: $data");

    await DataService()
        .genericDioPutCall('/auth/update-profile', data: data)
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Profile updated successfully');
            res = "OK";

            // Update local user data
            if (value.data != null && value.data['user'] != null) {
              _saveUserData(value.data['user']);
              print('✅ Updated user data saved locally');
            }
          }
        })
        .catchError((err) {
          print('Update Profile Service Error: $err');
        });

    return res;
  }

  /// Update biometric authentication status on the backend
  Future<String> updateBiometricStatus({required bool isBiometric}) async {
    var res = "";

    var data = {"isBiometric": isBiometric};

    print("Update Biometric Status data: $data");

    await DataService()
        .genericDioPutCall('/auth/biometric-status', data: data)
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Biometric status updated successfully');
            res = "OK";

            // Update local user data if available
            if (value.data != null && value.data['data'] != null) {
              print('Biometric status on server: ${value.data['data']['isBiometric']}');
            }
          }
        })
        .catchError((err) {
          print('Update Biometric Status Service Error: $err');
        });

    return res;
  }

  /// Get biometric status for current user
  Future<bool> getBiometricStatus() async {
    try {
      final user = await getUserData();
      return user?.isBiometric ?? false;
    } catch (e) {
      print('Error getting biometric status: $e');
      return false;
    }
  }

  // ============ TWO-FACTOR AUTHENTICATION (2FA) ============

  /// Enable 2FA - Get QR code for setup
  Future<Map<String, dynamic>?> enable2FA() async {
    try {
      print("Enabling 2FA...");

      final response = await DataService().genericDioPostCall('/auth/2fa/enable', data: {});

      if (response != null && response.statusCode != null && response.statusCode! <= 201) {
        print('✅ 2FA setup initiated successfully');
        
        if (response.data != null && response.data['data'] != null) {
          return {
            'qrCode': response.data['data']['qrCode'],
            'manualEntryKey': response.data['data']['manualEntryKey'],
            'otpauthUrl': response.data['data']['otpauthUrl'],
          };
        }
      }

      return null;
    } catch (e) {
      print('Enable 2FA Service Error: $e');
      return null;
    }
  }

  /// Verify 2FA token to complete setup
  Future<String> verify2FA({required String token}) async {
    var res = "";

    var data = {"token": token};

    print("Verify 2FA data: $data");

    await DataService()
        .genericDioPostCall('/auth/2fa/verify', data: data)
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ 2FA verified and enabled successfully');
            res = "OK";

            // Update local user data if available
            if (value.data != null && value.data['data'] != null) {
              print('2FA status: enabled');
            }
          }
        })
        .catchError((err) {
          print('Verify 2FA Service Error: $err');
        });

    return res;
  }

  /// Disable 2FA
  Future<String> disable2FA() async {
    var res = "";

    print("Disabling 2FA...");

    await DataService()
        .genericDioPostCall('/auth/2fa/disable', data: {})
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ 2FA disabled successfully');
            res = "OK";
          }
        })
        .catchError((err) {
          print('Disable 2FA Service Error: $err');
        });

    return res;
  }

  /// Login with 2FA (email, password, and optional 2FA token)
  Future<Map<String, dynamic>> loginWith2FA({
    required String email,
    required String password,
    String? token,
    Map<String, dynamic>? deviceInfo,
  }) async {
    print('🔵 2FA LOGIN API CALLED');
    print('Email: $email');
    print('Token provided: ${token != null && token.isNotEmpty ? "YES" : "NO"}');
    print('Device info received: ${deviceInfo != null ? "YES" : "NO"}');
    
    Map<String, dynamic> data = {
      "email": email,
      "password": password,
      if (token != null && token.isNotEmpty) "token": token,
    };

    // Add device info if provided
    if (deviceInfo != null) {
      print('📱 Device info being sent: $deviceInfo');
      data.addAll(deviceInfo);
    } else {
      print('⚠️ No device info to send');
    }

    print("Login with 2FA data keys: ${data.keys.toList()}");

    try {
      final value = await DataService()
          .genericDioPostCall('/auth/login-2fa', data: data);
      
      if (value != null && value.statusCode != null && value.statusCode! <= 201) {
        final responseData = value.data;
        
        // Check if 2FA is required
        if (responseData['requires2FA'] == true) {
          print('⚠️ 2FA verification required');
          return {
            'status': '2FA_REQUIRED',
            'message': responseData['message'] ?? '2FA verification required',
          };
        }
        
        // Login successful
        if (responseData['success'] == true) {
          print('✅ Login successful');
          
          // Save token if available (must complete before register-fcm-token runs)
          if (responseData['data'] != null && responseData['data']['access_token'] != null) {
            await _saveToken(responseData['data']['access_token']);
          }

          // Save user data if available
          if (responseData['data'] != null && responseData['data']['user'] != null) {
            await _saveUserData(responseData['data']['user']);
          }
          
          return {
            'status': 'OK',
            'message': responseData['message'] ?? 'Login successful',
          };
        }
      }
      
      return {
        'status': 'ERROR',
        'message': 'Login failed',
      };
    } catch (err) {
      print('Login with 2FA Service Error: $err');
      return {
        'status': 'ERROR',
        'message': 'Login failed: $err',
      };
    }
  }

  /// Get 2FA status for current user
  Future<bool> get2FAStatus() async {
    try {
      final user = await getUserData();
      return user?.isTwoFactorEnabled ?? false;
    } catch (e) {
      print('Error getting 2FA status: $e');
      return false;
    }
  }

  // ============ CHANGE PASSWORD ============

  /// Change password
  Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    var res = "";

    var data = {
      "currentPassword": currentPassword,
      "newPassword": newPassword,
    };

    print("Change Password request");

    await DataService()
        .genericDioPutCall('/auth/change-password', data: data)
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Password changed successfully');
            res = "OK";
          }
        })
        .catchError((err) {
          print('Change Password Service Error: $err');
        });

    return res;
  }

  // ============ DEVICE MANAGEMENT ============

  /// Get all user devices
  Future<List<Map<String, dynamic>>> getUserDevices({String? currentDeviceId}) async {
    try {
      print("Get User Devices request");

      // Use query parameters for GET request
      Map<String, dynamic>? queryParams = currentDeviceId != null 
          ? {"currentDeviceId": currentDeviceId} 
          : null;

      final response = await DataService()
          .genericDioGetCall('/auth/devices', queryParameters: queryParams);

      if (response != null && response.statusCode != null && response.statusCode! <= 201) {
        print('✅ Devices fetched successfully');
        final devices = response.data['devices'] as List<dynamic>;
        return devices.cast<Map<String, dynamic>>();
      }

      return [];
    } catch (err) {
      print('Get User Devices Service Error: $err');
      return [];
    }
  }

  /// Logout from a specific device
  Future<String> logoutDevice(String deviceId) async {
    var res = "";

    var data = {
      "deviceId": deviceId,
    };

    print("Logout Device request");

    await DataService()
        .genericDioPostCall('/auth/logout-device', data: data)
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Device logged out successfully');
            res = "OK";
          }
        })
        .catchError((err) {
          print('Logout Device Service Error: $err');
        });

    return res;
  }

  /// Logout from all devices except current
  Future<String> logoutAllDevices({String? currentDeviceId}) async {
    var res = "";

    var data = currentDeviceId != null ? {"currentDeviceId": currentDeviceId} : null;

    print("Logout All Devices request");

    await DataService()
        .genericDioPostCall('/auth/logout-all-devices', data: data)
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ All devices logged out successfully');
            res = "OK";
          }
        })
        .catchError((err) {
          print('Logout All Devices Service Error: $err');
        });

    return res;
  }

  /// Get login history
  Future<List<Map<String, dynamic>>> getLoginHistory({
    int? limit,
    String? status,
    String? startDate,
    String? endDate,
  }) async {
    List<Map<String, dynamic>> history = [];

    // Build query parameters
    Map<String, dynamic> queryParams = {};
    if (limit != null) queryParams['limit'] = limit.toString();
    if (status != null) queryParams['status'] = status;
    if (startDate != null) queryParams['startDate'] = startDate;
    if (endDate != null) queryParams['endDate'] = endDate;

    print("Get Login History request with params: $queryParams");

    await DataService()
        .genericDioGetCall('/auth/login-history', queryParameters: queryParams)
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Login history retrieved successfully');
            if (value.data != null && value.data['data'] != null) {
              history = List<Map<String, dynamic>>.from(value.data['data']);
            }
          }
        })
        .catchError((err) {
          print('Get Login History Service Error: $err');
        });

    return history;
  }

  /// Get login statistics
  Future<Map<String, dynamic>?> getLoginStatistics() async {
    Map<String, dynamic>? statistics;

    print("Get Login Statistics request");

    await DataService()
        .genericDioGetCall('/auth/login-statistics')
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('✅ Login statistics retrieved successfully');
            if (value.data != null && value.data['data'] != null) {
              statistics = value.data['data'];
            }
          }
        })
        .catchError((err) {
          print('Get Login Statistics Service Error: $err');
        });

    return statistics;
  }
}
