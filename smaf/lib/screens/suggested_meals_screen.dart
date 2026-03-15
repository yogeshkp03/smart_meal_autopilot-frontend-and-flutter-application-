// FILE: lib/screens/suggested_meals_screen.dart
// PURPOSE: Displays food suggestions based on user autopilot preferences.

import 'package:flutter/material.dart';
import '../models/menu_item.dart';
import '../models/restaurant_model.dart';
import '../services/api_service.dart';

class SuggestedMealsScreen extends StatefulWidget {
  final int userId;
  final double? maxBudget;
  final List<MenuItem>? initialRecommendations; // optional precomputed list for prototypes

  const SuggestedMealsScreen({super.key, required this.userId, this.maxBudget, this.initialRecommendations});

  @override
  State<SuggestedMealsScreen> createState() => _SuggestedMealsScreenState();
}

class _SuggestedMealsScreenState extends State<SuggestedMealsScreen> {
  final ApiService _apiService = ApiService();
  List<MenuItem> _recommendations = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // If initial recommendations provided, use them; otherwise load from API
    if (widget.initialRecommendations != null) {
      _recommendations = widget.initialRecommendations!;
      _isLoading = false;
    } else {
      _loadRecommendations();
    }
  }

  Future<void> _loadRecommendations() async {
    setState(() => _isLoading = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final items = await _apiService.getRecommendations(widget.userId);
      final filtered = (widget.maxBudget != null)
          ? items.where((m) => m.price <= widget.maxBudget!).toList()
          : items;

      if (!mounted) return;
      setState(() {
        _recommendations = filtered;
        _isLoading = false;
        _error = null;
      });

      if (widget.maxBudget != null && items.length != filtered.length) {
        messenger.showSnackBar(SnackBar(content: Text('Showing ${filtered.length} items within budget ₹${widget.maxBudget!.toStringAsFixed(0)}')));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Autopilot Matches'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Error: $_error'),
                      const SizedBox(height: 12),
                      ElevatedButton(onPressed: _loadRecommendations, child: const Text('Retry')),
                    ],
                  ),
                )
              : _recommendations.isEmpty
                  ? const Center(child: Text('No recommendations found. Try adjusting your preferences.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _recommendations.length,
                      itemBuilder: (context, index) {
                        final item = _recommendations[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                                  ? Image.network(
                                      item.imageUrl!,
                                      width: 56,
                                      height: 56,
                                      fit: BoxFit.cover,
                                      errorBuilder: (c, e, st) => Container(
                                        width: 56,
                                        height: 56,
                                        color: Colors.deepOrange.shade100,
                                        alignment: Alignment.center,
                                        child: Text(item.name.isNotEmpty ? item.name[0] : '?', style: const TextStyle(color: Colors.white)),
                                      ),
                                    )
                                  : Container(
                                      width: 56,
                                      height: 56,
                                      color: Colors.deepOrange.shade100,
                                      alignment: Alignment.center,
                                      child: Text(item.name.isNotEmpty ? item.name[0] : '?', style: const TextStyle(color: Colors.white)),
                                    ),
                            ),
                            title: Text(item.name),
                            subtitle: Text('${item.restaurantName} • ₹${item.price.toStringAsFixed(0)} • ${item.calories} cal • ${item.dietType}'),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('Protein: ${item.proteinGrams}g'),
                                const SizedBox(height: 6),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    final cartEntry = FoodItem(
                                      name: item.name,
                                      price: item.price,
                                      calories: item.calories,
                                      nutritionIndex: item.dietType,
                                      imageUrl: item.imageUrl ?? '',
                                    );
                                    GlobalCart.items.add(cartEntry);
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${item.name} added to cart')));
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.add_shopping_cart, size: 16),
                                  label: const Text('Add'),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), textStyle: const TextStyle(fontSize: 12)),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}
