import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  Future<String> verifyEmail({required String email, required String otp}) async {
    var res = "";

    var data = {"email": email, "otp": otp};

    print("Verify Email data: $data");

    await DataService()
        .genericDioPostCall('/auth/verifyEmail', data: data)
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('Email Verified Successfully');
            res = "OK";

            // Save token if available
            if (value.data != null && value.data['token'] != null) {
              _saveToken(value.data['token']);
            }

            // Save user data if available (backend might return user data)
            if (value.data != null && value.data['user'] != null) {
              _saveUserData(value.data['user']);
            }

            // Clear saved email after verification
            _clearSavedEmail();
          }
        })
        .catchError((err) {
          print('Verify Email Service Error: $err');
        });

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
  Future<String> login({required String email, required String password}) async {
    var res = "";

    var data = {"email": email, "password": password};

    print("Login data: $data");

    await DataService()
        .genericDioPostCall('/auth/login', data: data)
        .then((value) {
          if (value != null && value.statusCode != null && value.statusCode! <= 201) {
            print('Login Successful');
            res = "OK";

            // Save token if available
            if (value.data != null && value.data['token']['access_token'] != null) {
              _saveToken(value.data['token']['access_token']);
            }

            // Save user data if available
            if (value.data != null && value.data['user'] != null) {
              _saveUserData(value.data['user']);
            }
          }
        })
        .catchError((err) {
          print('Login Service Error: $err');
        });

    return res;
  }

  /// Save JWT token
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwtToken', token);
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

  /// Clear token (logout)
  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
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
}
