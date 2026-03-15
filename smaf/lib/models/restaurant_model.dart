// FILE: lib/models/restaurant_model.dart

class FoodItem {
  final String name;
  final double price;
  final int calories;
  final String nutritionIndex;
  final String imageUrl; // NEW: Added image for food

  FoodItem({
    required this.name,
    required this.price,
    required this.calories,
    required this.nutritionIndex,
    required this.imageUrl,
  });
}

class Restaurant {
  final String name;
  final String location;
  final double rating;
  final int deliveryTimeMins;
  final List<FoodItem> menu;
  final int visits;
  final String imageUrl; // NEW: Added image for the restaurant banner

  Restaurant({
    required this.name,
    required this.location,
    required this.rating,
    required this.deliveryTimeMins,
    required this.menu,
    required this.visits,
    required this.imageUrl,
  });
}

// --- GLOBAL CART LOGIC START ---
// A simple way to store cart items across different screens for your prototype
class GlobalCart {
  static List<FoodItem> items = [];
  
  static double getTotal() {
    return items.fold(0, (sum, item) => sum + item.price);
  }
}
// --- GLOBAL CART LOGIC END ---