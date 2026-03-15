// lib/models/user_preference.dart
class UserPreference {
  final String dietType;
  final int calorieLimit;
  final double budget;

  UserPreference({
    required this.dietType,
    required this.calorieLimit,
    required this.budget,
  });

  factory UserPreference.fromJson(Map<String, dynamic> json) => UserPreference(
    dietType: json['dietType'],
    calorieLimit: json['calorieLimit'],
    budget: json['budget'],
  );

  Map<String, dynamic> toJson() => {
    'dietType': dietType,
    'calorieLimit': calorieLimit,
    'budget': budget,
  };
}