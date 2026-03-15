import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../config.dart';

class Preference {
  final int id;
  final String dietType;
  final int calorieLimit;
  final double budget;
  final DateTime savedAt;

  Preference({
    required this.id,
    required this.dietType,
    required this.calorieLimit,
    required this.budget,
    required this.savedAt,
  });

  factory Preference.fromJson(Map<String, dynamic> json) {
    return Preference(
      id: json['id'] as int,
      dietType: json['dietType'] as String? ?? 'Not specified',
      calorieLimit: json['calorieLimit'] as int? ?? 2000,
      budget: (json['budget'] as num?)?.toDouble() ?? 0.0,
      savedAt: json['savedAt'] != null
          ? DateTime.parse(json['savedAt'] as String)
          : DateTime.now(),
    );
  }
}

class PreferencesHistoryScreen extends StatefulWidget {
  final int userId;

  const PreferencesHistoryScreen({super.key, required this.userId});

  @override
    State<PreferencesHistoryScreen> createState() =>
      _PreferencesHistoryScreenState();
}

class _PreferencesHistoryScreenState extends State<PreferencesHistoryScreen> {
  late Future<List<Preference>> _preferenceFuture;
  // Use platform-aware base URL.
  final Dio _dio = Dio(BaseOptions(baseUrl: getBaseUrl()));

  @override
  void initState() {
    super.initState();
    _preferenceFuture = _getPreferencesHistory();
  }

  Future<List<Preference>> _getPreferencesHistory() async {
    try {
      final response = await _dio.get(
        '/preferences/history/${widget.userId}',
      );

      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        return data.map((p) => Preference.fromJson(p)).toList();
      }
      throw Exception('Failed to load preferences');
    } catch (e) {
      debugPrint('Error loading preferences: $e');
      return [];
    }
  }

  void _usePreference(Preference preference) {
    // TODO: Implement logic to use this preference for current session
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Using preference: ${preference.dietType}, ${preference.calorieLimit} cal, \$${preference.budget.toStringAsFixed(2)}',
        ),
      ),
    );
    Navigator.pop(context, preference);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Previous Preferences'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Preference>>(
        future: _preferenceFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final preferences = snapshot.data ?? [];

          if (preferences.isEmpty) {
            return const Center(
              child: Text('No saved preferences yet'),
            );
          }

          return ListView.builder(
            itemCount: preferences.length,
            itemBuilder: (context, index) {
              final preference = preferences[index];
              return Card(
                margin: const EdgeInsets.all(8.0),
                child: ListTile(
                  title: Text(preference.dietType),
                  subtitle: Text(
                    'Calories: ${preference.calorieLimit} | Budget: \$${preference.budget.toStringAsFixed(2)}\nSaved: ${preference.savedAt.toString().split('.')[0]}',
                  ),
                  trailing: ElevatedButton.icon(
                    onPressed: () => _usePreference(preference),
                    icon: const Icon(Icons.check),
                    label: const Text('Use'),
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
