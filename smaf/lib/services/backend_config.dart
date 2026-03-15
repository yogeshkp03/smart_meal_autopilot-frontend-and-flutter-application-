import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import '../config.dart';

const String _kSavedBaseUrlKey = 'backend_base_url';

Future<String?> getSavedBaseUrl() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(_kSavedBaseUrlKey);
}

Future<void> setSavedBaseUrl(String url) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_kSavedBaseUrlKey, url);
}

/// Tries a set of common ports and host mappings to find a reachable backend.
/// Returns the first working base URL (e.g. http://10.0.2.2:8080) or null.
Future<String?> detectBackendUrl({List<int>? ports, List<String>? hosts, Duration timeout = const Duration(seconds: 1)}) async {
  ports ??= [8080, 3000, 4200, 5000, 8000];
  hosts ??= ['10.0.2.2', 'localhost', '127.0.0.1'];

  for (final host in hosts) {
    for (final port in ports) {
      final candidate = 'http://$host:$port';
      try {
        final dio = Dio(BaseOptions(baseUrl: candidate, connectTimeout: timeout, receiveTimeout: timeout));
        final resp = await dio.get('/');
        if (resp.statusCode != null && resp.statusCode! < 500) {
          return candidate;
        }
      } catch (_) {
        // ignore and continue
      }
    }
  }
  return null;
}

/// Returns the effective base URL: saved override or platform default.
Future<String> getEffectiveBaseUrl() async {
  final saved = await getSavedBaseUrl();
  if (saved != null && saved.isNotEmpty) return saved;
  return getBaseUrl();
}
