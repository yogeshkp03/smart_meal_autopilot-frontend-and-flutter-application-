// lib/models/menu_item.dart
class MenuItem {
  final int id;
  final String name;
  final String restaurantName;
  final String dietType;
  final int calories;
  final double price;
  final int proteinGrams;
  final String carbsLevel; // LOW, MEDIUM, HIGH
  final String fatLevel;   // LOW, MEDIUM, HIGH
  final String? imageUrl;

  MenuItem({
    required this.id,
    required this.name,
    required this.restaurantName,
    required this.dietType,
    required this.calories,
    required this.price,
    required this.proteinGrams,
    required this.carbsLevel,
    required this.fatLevel,
    this.imageUrl,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
    id: json['id'],
    name: json['name'],
    restaurantName: json['restaurantName'],
    dietType: json['dietType'],
    calories: json['calories'],
    price: (json['price'] as num).toDouble(),
    proteinGrams: json['proteinGrams'] ?? 0,
    carbsLevel: json['carbsLevel'] ?? 'MEDIUM',
    fatLevel: json['fatLevel'] ?? 'MEDIUM',
    imageUrl: json['imageUrl'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'restaurantName': restaurantName,
    'dietType': dietType,
    'calories': calories,
    'price': price,
    'proteinGrams': proteinGrams,
    'carbsLevel': carbsLevel,
    'fatLevel': fatLevel,
    'imageUrl': imageUrl,
  };
}