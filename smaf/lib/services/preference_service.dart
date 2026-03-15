import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'backend_config.dart';

class PreferenceService {
  Dio _createDio(String baseUrl) => Dio(BaseOptions(baseUrl: baseUrl));

  // Save a preference
  Future<bool> savePreference({
    required int userId,
    required String dietType,
    required int calorieLimit,
    required double budget,
  }) async {
    try {
      final base = await getEffectiveBaseUrl();
      final dio = _createDio(base);
      final response = await dio.post(
        '/preferences/$userId',
        data: {
          'userId': userId,
          'dietType': dietType,
          'calorieLimit': calorieLimit,
          'budget': budget,
        },
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint('Error saving preference: $e');
      return false;
    }
  }

  // Get current preference for user
  Future<Map<String, dynamic>?> getPreference(int userId) async {
    try {
      final base = await getEffectiveBaseUrl();
      final dio = _createDio(base);
      final response = await dio.get('/preferences/$userId');

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching preference: $e');
      return null;
    }
  }

  // Get last 5 preferences for user
  Future<List<Map<String, dynamic>>> getLast5Preferences(int userId) async {
    try {
      final base = await getEffectiveBaseUrl();
      final dio = _createDio(base);
      final response = await dio.get('/preferences/history/$userId');

      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        return data.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching history: $e');
      return [];
    }
  }
}
