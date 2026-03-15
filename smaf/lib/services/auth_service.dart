import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'backend_config.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthService {
  Dio _createDio(String baseUrl) => Dio(BaseOptions(baseUrl: baseUrl));

  // Signup with OTP
  Future<Map<String, dynamic>> signupWithOTP({
    required String name,
    required String email,
    required String phoneNumber,
  }) async {
    try {
      final base = await getEffectiveBaseUrl();
      final dio = _createDio(base);
      final response = await dio.post(
        '/auth/signup',
        data: {
          'name': name,
          'email': email,
          'phoneNumber': phoneNumber,
          'loginMethod': 'OTP',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'userId': response.data['userId'],
          'message': response.data['message'] ?? 'OTP sent successfully',
        };
      }
      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to signup',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // Signup with password
  Future<Map<String, dynamic>> signupWithPassword({
    required String name,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final base = await getEffectiveBaseUrl();
      final dio = _createDio(base);
      final response = await dio.post(
        '/auth/signup',
        data: {
          'name': name,
          'email': email,
          'phoneNumber': phoneNumber,
          'loginMethod': 'PASSWORD',
          'password': password,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final user = User.fromJson(response.data);
        await _saveUserLocally(user);
        return {
          'success': true,
          'user': user,
          'message': 'Signup successful',
        };
      }
      return {
        'success': false,
        'message': response.data['message'] ?? 'Failed to signup',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // Login with OTP
  Future<Map<String, dynamic>> loginWithOTP({
    required String phoneNumber,
  }) async {
    try {
      final base = await getEffectiveBaseUrl();
      final dio = _createDio(base);
      final response = await dio.post(
        '/auth/login',
        data: {
          'phoneNumber': phoneNumber,
          'loginMethod': 'OTP',
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'userId': response.data['userId'],
          'message': response.data['message'] ?? 'OTP sent successfully',
        };
      }
      return {
        'success': false,
        'message': response.data['message'] ?? 'User not found',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // Login with password
  Future<Map<String, dynamic>> loginWithPassword({
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final base = await getEffectiveBaseUrl();
      final dio = _createDio(base);
      final response = await dio.post(
        '/auth/login',
        data: {
          'phoneNumber': phoneNumber,
          'loginMethod': 'PASSWORD',
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final user = User.fromJson(response.data);
        await _saveUserLocally(user);
        return {
          'success': true,
          'user': user,
          'message': 'Login successful',
        };
      }
      return {
        'success': false,
        'message': response.data['message'] ?? 'Invalid credentials',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // Verify OTP
  Future<Map<String, dynamic>> verifyOTP({
    required int userId,
    required String otpCode,
  }) async {
    try {
      final base = await getEffectiveBaseUrl();
      final dio = _createDio(base);
      final response = await dio.post(
        '/auth/verify-otp',
        data: {
          'userId': userId,
          'otpCode': otpCode,
        },
      );

      if (response.statusCode == 200) {
        final user = User.fromJson(response.data);
        await _saveUserLocally(user);
        return {
          'success': true,
          'user': user,
          'message': 'OTP verified successfully',
        };
      }
      return {
        'success': false,
        'message': response.data['message'] ?? 'Invalid OTP',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // Logout
  Future<void> logout(int userId) async {
    try {
      final base = await getEffectiveBaseUrl();
      final dio = _createDio(base);
      await dio.post('/auth/logout/$userId');
      await _clearUserLocally();
    } catch (e) {
      debugPrint('Logout error: $e');
      await _clearUserLocally();
    }
  }

  // Save user to shared preferences
  Future<void> _saveUserLocally(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_id', user.id.toString());
    await prefs.setString('user_name', user.name);
    await prefs.setString('user_email', user.email);
    await prefs.setString('user_phone', user.phoneNumber);
    await prefs.setString('user_login_method', user.loginMethod);
    if (user.sessionExpiryTime != null) {
      await prefs.setString('session_expiry', user.sessionExpiryTime!.toIso8601String());
    }
  }

  // Get user from shared preferences
  Future<User?> getLocalUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');

    if (userId == null) return null;

    return User(
      id: int.tryParse(userId),
      name: prefs.getString('user_name') ?? '',
      email: prefs.getString('user_email') ?? '',
      phoneNumber: prefs.getString('user_phone') ?? '',
      loginMethod: prefs.getString('user_login_method') ?? 'OTP',
      sessionExpiryTime: prefs.getString('session_expiry') != null
          ? DateTime.parse(prefs.getString('session_expiry')!)
          : null,
    );
  }

  // Clear user from shared preferences
  Future<void> _clearUserLocally() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    await prefs.remove('user_name');
    await prefs.remove('user_email');
    await prefs.remove('user_phone');
    await prefs.remove('user_login_method');
    await prefs.remove('session_expiry');
  }

  // Check if user is logged in and session is valid
  Future<bool> isLoggedIn() async {
    final user = await getLocalUser();
    if (user == null) return false;
    return user.isSessionValid();
  }
}
