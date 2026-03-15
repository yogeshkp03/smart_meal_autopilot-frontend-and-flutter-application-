// FILE: lib/data/mock_data.dart

import '../models/restaurant_model.dart';

List<Restaurant> mockRestaurants = [
  Restaurant(
    name: 'Healthy Bites & Bowls',
    location: 'South Delhi',
    rating: 4.5,
    deliveryTimeMins: 30,
    visits: 120,
    imageUrl: 'https://images.unsplash.com/photo-1490645935967-10de6ba17061?w=500&q=80',
    menu: [
      FoodItem(name: 'Quinoa Power Bowl', price: 250, calories: 320, nutritionIndex: 'High Protein', imageUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=500&q=80'),
      FoodItem(name: 'Avocado Toast', price: 180, calories: 250, nutritionIndex: 'Healthy Fats', imageUrl: 'https://images.unsplash.com/photo-1541519227354-08fa5d50c44d?w=500&q=80'),
    ],
  ),
  Restaurant(
    name: 'Fit Fuel Cafe',
    location: 'Electronic City',
    rating: 4.8,
    deliveryTimeMins: 20,
    visits: 250, // High visit count!
    imageUrl: 'https://images.unsplash.com/photo-1494390248081-4e521a5940db?w=500&q=80',
    menu: [
      FoodItem(name: 'Oats & Berry Smoothie', price: 150, calories: 210, nutritionIndex: 'High Fiber', imageUrl: 'https://images.unsplash.com/photo-1556881286-fc6915169721?w=500&q=80'),
      FoodItem(name: 'Keto Grilled Salmon', price: 450, calories: 400, nutritionIndex: 'High Fat, Low Carb', imageUrl: 'https://images.unsplash.com/photo-1467003909585-2f8a72700288?w=500&q=80'),
    ],
  ),
  Restaurant(
    name: 'Purani Dilli Flavours',
    location: 'Old Delhi',
    rating: 4.2,
    deliveryTimeMins: 45,
    visits: 85,
    imageUrl: 'https://images.unsplash.com/photo-1585937421612-70a008356fbe?w=500&q=80',
    menu: [
      FoodItem(name: 'Diet Paneer Tikka', price: 220, calories: 280, nutritionIndex: 'High Protein', imageUrl: 'https://images.unsplash.com/photo-1567188040759-fb8a883dc6d4?w=500&q=80'),
    ],
  ),
  Restaurant(
    name: 'Green Leaf Vegan',
    location: 'Noida',
    rating: 4.6,
    deliveryTimeMins: 25,
    visits: 190,
    imageUrl: 'https://images.unsplash.com/photo-1511690656952-34342bb7c2f2?w=500&q=80',
    menu: [
      FoodItem(name: 'Tofu Wrap', price: 200, calories: 310, nutritionIndex: 'Vegan, Iron', imageUrl: 'https://images.unsplash.com/photo-1626804475297-41609ae08bce?w=500&q=80'),
    ],
  ),
  Restaurant(
    name: 'Gym Bro Kitchen',
    location: 'Gurugram',
    rating: 4.3,
    deliveryTimeMins: 35,
    visits: 300,
    imageUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=500&q=80',
    menu: [
      FoodItem(name: 'Boiled Chicken Breast', price: 300, calories: 250, nutritionIndex: 'Ultra High Protein', imageUrl: 'https://images.unsplash.com/photo-1604908176997-125f25cc6f3d?w=500&q=80'),
    ],
  ),
  Restaurant(
    name: 'The Salad Story',
    location: 'Ghaziabad',
    rating: 4.1,
    deliveryTimeMins: 40,
    visits: 60,
    imageUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=500&q=80',
    menu: [
      FoodItem(name: 'Mediterranean Salad', price: 280, calories: 220, nutritionIndex: 'High Vitamins', imageUrl: 'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=500&q=80'),
    ],
  ),
  Restaurant(
    name: 'East End Eats',
    location: 'East Delhi',
    rating: 3.9,
    deliveryTimeMins: 50,
    visits: 45,
    imageUrl: 'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=500&q=80',
    menu: [
      FoodItem(name: 'Multigrain Roti Thali', price: 180, calories: 450, nutritionIndex: 'Balanced Carbs', imageUrl: 'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=500&q=80'),
    ],
  ),
];