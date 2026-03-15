// lib/services/api_service.dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'backend_config.dart';
import '../models/menu_item.dart';
import '../models/user_preference.dart';

class ApiService {
  // Use 10.0.2.2 for Android emulator, localhost for physical device or web
  // For iOS emulator, use localhost
  Dio _createDio(String baseUrl) => Dio(BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        validateStatus: (status) => status != null && status < 500,
      ));

  ApiService() {
    // nothing to do — interceptors will be added on instantiated dio per call
  }

  // Get all menu items
  Future<List<MenuItem>> getMenuItems() async {
    try {
      final base = await getEffectiveBaseUrl();
      final dio = _createDio(base);
      dio.interceptors.add(LogInterceptor(logPrint: (obj) => debugPrint('Dio Log: $obj')));
      final response = await dio.get('/menu-items');
      return (response.data as List).map((json) => MenuItem.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load menu items: $e');
    }
  }

  // Get recommendations for user
  Future<List<MenuItem>> getRecommendations(int userId) async {
    try {
      final base = await getEffectiveBaseUrl();
      final dio = _createDio(base);
      dio.interceptors.add(LogInterceptor(logPrint: (obj) => debugPrint('Dio Log: $obj')));
      final response = await dio.get('/recommend/$userId');
      return (response.data as List).map((json) => MenuItem.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load recommendations: $e');
    }
  }

  // Save user preferences
  Future<void> savePreferences(int userId, UserPreference preference) async {
    final base = await getEffectiveBaseUrl();
    final dio = _createDio(base);
    // Try a couple of times for transient network issues
    const int maxAttempts = 2;
    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final response = await dio.post('/preferences/$userId', data: preference.toJson());
        if (response.statusCode == 200 || response.statusCode == 201) {
          return;
        }
        throw Exception('Server returned status code: ${response.statusCode}');
      } catch (e) {
        if (attempt == maxAttempts) {
          // Provide a detailed error including the base URL and underlying error
          if (e is DioException) {
            final status = e.response?.statusCode;
            throw Exception('Failed to save preferences to $base: ${e.message} (status: $status)');
          }
          throw Exception('Failed to save preferences to $base: $e');
        }
        // otherwise wait a short backoff then retry
        await Future.delayed(Duration(milliseconds: 250 * attempt));
      }
    }
  }

  // Get user preferences
  Future<UserPreference?> getPreferences(int userId) async {
    try {
      final base = await getEffectiveBaseUrl();
      final dio = _createDio(base);
      final response = await dio.get('/preferences/$userId');
      if (response.data != null) {
        return UserPreference.fromJson(response.data);
      }
      return null;
    } catch (e) {
      return null; // Return null if preferences don't exist
    }
  }
}