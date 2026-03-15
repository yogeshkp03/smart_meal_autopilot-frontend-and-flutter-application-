// FILE: lib/widgets/autopilot_bottom_sheet.dart
// PURPOSE: The core UI for selecting meal preferences, times, macros, and budget.
// NOTE: Codebase structured for final project evaluation and submission to Ms. Megha Saxena.
// TODO: [BACKEND API] All selected values and auto-suggestions will need to be synced via API.

import 'package:flutter/material.dart';
import '../screens/suggested_meals_screen.dart';
import '../screens/preferences_history_screen.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/user_preference.dart';
import '../models/menu_item.dart';
import '../data/mock_data.dart';
// --- AUTOPILOT FORM START ---
class AutopilotBottomSheet extends StatefulWidget {
  const AutopilotBottomSheet({super.key});

  @override
  State<AutopilotBottomSheet> createState() => _AutopilotBottomSheetState();
}

class _AutopilotBottomSheetState extends State<AutopilotBottomSheet> {
  String _selectedMeal = '';
  String _selectedDietType = 'VEG';

  final List<TimeOfDay?> _snackTimes = [null, null, null];
  TimeOfDay? _mainMealTime;
  double _budget = 0.0;

  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();

  final Map<String, bool> _nutrientEnabled = {
    'Calories': false,
    'Protein': false,
    'Carbs': false,
    'Fats': false,
    'Fiber': false,
    'Calcium': false,
    'Potassium': false,
    'Iron': false,
    'Vitamin D': false,
    'Sodium': false,
    'Added Sugars': false,
  };

  final Map<String, TextEditingController> _nutrientControllers = {
    'Calories': TextEditingController(),
    'Protein': TextEditingController(),
    'Carbs': TextEditingController(),
    'Fats': TextEditingController(),
    'Fiber': TextEditingController(),
    'Calcium': TextEditingController(),
    'Potassium': TextEditingController(),
    'Iron': TextEditingController(),
    'Vitamin D': TextEditingController(),
    'Sodium': TextEditingController(),
    'Added Sugars': TextEditingController(),
  };

  @override
  void dispose() {
    for (final c in _nutrientControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _selectTime(BuildContext context, {int snackIndex = -1}) async {
    final TimeOfDay? picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) {
      if (!mounted) return;
      setState(() {
        if (snackIndex >= 0) {
          _snackTimes[snackIndex] = picked;
        } else {
          _mainMealTime = picked;
        }
      });
    }
  }

  void _triggerAutoSuggest() {
    setState(() {
      _nutrientControllers.forEach((key, controller) {
        if (_nutrientEnabled[key] == false) {
          switch (key) {
            case 'Protein':
              controller.text = 'Suggestion: 25g';
              break;
            case 'Carbs':
              controller.text = 'Suggestion: 50g';
              break;
            case 'Fats':
              controller.text = 'Suggestion: 15g';
              break;
            case 'Fiber':
              controller.text = 'Suggestion: 10g';
              break;
            case 'Calories':
              controller.text = 'Suggestion: 450 kcal';
              break;
            default:
              break;
          }
        }
      });
    });
  }

  Widget _buildNutrientRow(String title, String hint) {
    return Row(
      children: [
        Checkbox(
          value: _nutrientEnabled[title],
          activeColor: Colors.deepOrange,
          onChanged: (bool? value) {
            setState(() {
              _nutrientEnabled[title] = value ?? false;
              if (_nutrientEnabled[title] == true) {
                _nutrientControllers[title]!.clear();
                _triggerAutoSuggest();
              }
            });
          },
        ),
        Expanded(
          child: TextField(
            controller: _nutrientControllers[title],
            enabled: _nutrientEnabled[title],
            decoration: InputDecoration(labelText: title, hintText: hint, isDense: true),
            keyboardType: TextInputType.number,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
      child: DraggableScrollableSheet(
        initialChildSize: 0.9,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (_, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text('Smart Autopilot Preferences', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
                ),
                const SizedBox(height: 20),

                FutureBuilder<bool>(
                  future: _authService.isLoggedIn(),
                  builder: (context, snapshot) {
                    if (snapshot.hasData && snapshot.data == true) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.orangeAccent),
                            onPressed: () async {
                              final navigator = Navigator.of(context);
                              final messenger = ScaffoldMessenger.of(context);
                              final user = await _authService.getLocalUser();
                              if (user != null) {
                                final result = await navigator.push(MaterialPageRoute(builder: (c) => PreferencesHistoryScreen(userId: user.id!)));
                                if (!mounted) return;
                                if (result != null) {
                                  messenger.showSnackBar(const SnackBar(content: Text('Using saved preference')));
                                  navigator.pop();
                                }
                              }
                            },
                            icon: const Icon(Icons.history),
                            label: const Text('View Previous Preferences'),
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),

                const Text('1. Select Meal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Wrap(
                  spacing: 8.0,
                  children: ['Breakfast', 'Lunch', 'Dinner', 'Snack/Tea'].map((meal) {
                    return ChoiceChip(
                      label: Text(meal),
                      selected: _selectedMeal == meal,
                      selectedColor: Colors.deepOrange.withAlpha((0.3 * 255).round()),
                      onSelected: (selected) {
                        setState(() => _selectedMeal = meal);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                const Text('1.5. Diet Type', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Wrap(
                  spacing: 8.0,
                  children: ['VEG', 'NON_VEG', 'VEGAN'].map((diet) {
                    return ChoiceChip(
                      label: Text(diet),
                      selected: _selectedDietType == diet,
                      selectedColor: Colors.deepOrange.withAlpha((0.3 * 255).round()),
                      onSelected: (selected) {
                        setState(() => _selectedDietType = diet);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                const Text('2. Time to Eat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                if (_selectedMeal == 'Snack/Tea') ...[
                  const Text('Select up to 3 snack times:', style: TextStyle(color: Colors.grey)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(3, (index) => ElevatedButton(onPressed: () => _selectTime(context, snackIndex: index), child: Text(_snackTimes[index]?.format(context) ?? 'Slot ${index + 1}'))),
                  ),
                ] else ...[
                  ElevatedButton.icon(onPressed: () => _selectTime(context), icon: const Icon(Icons.access_time), label: Text(_mainMealTime == null ? 'Select Time' : _mainMealTime!.format(context))),
                ],
                const SizedBox(height: 20),

                const Text('3. Preferred Diet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const Text('Tick the box to lock in your requirement. Unchecked boxes will show smart suggestions.', style: TextStyle(fontSize: 12, color: Colors.grey)),

                _buildNutrientRow('Calories', 'e.g., 500 kcal'),
                _buildNutrientRow('Protein', '10–35% (e.g., 30g)'),
                _buildNutrientRow('Carbs', '45–55% (e.g., 60g)'),
                _buildNutrientRow('Fats', '20–35% (e.g., 15g)'),
                _buildNutrientRow('Fiber', 'Target ~28g-34g daily'),
                _buildNutrientRow('Calcium', 'e.g., 1000mg'),
                _buildNutrientRow('Potassium', 'e.g., 3500mg'),
                _buildNutrientRow('Iron', 'e.g., 18mg'),
                _buildNutrientRow('Vitamin D', 'e.g., 600 IU'),
                _buildNutrientRow('Sodium', 'Limit < 2300mg'),
                _buildNutrientRow('Added Sugars', 'Limit < 10% kcal'),
                const SizedBox(height: 20),

                const Text('4. Meal Deal (Budget)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                TextField(
                  decoration: const InputDecoration(prefixText: '₹ ', hintText: 'Enter maximum amount willing to pay', border: OutlineInputBorder()),
                  keyboardType: TextInputType.number,
                  onChanged: (val) => _budget = double.tryParse(val) ?? 0,
                ),
                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange, padding: const EdgeInsets.symmetric(vertical: 15)),
                    onPressed: () async {
                      final navigator = Navigator.of(context);
                      final rootNavigator = Navigator.of(context, rootNavigator: true);
                      final messenger = ScaffoldMessenger.of(context);
                      final preference = UserPreference(dietType: _selectedDietType, calorieLimit: int.tryParse(_nutrientControllers['Calories']!.text) ?? 500, budget: _budget);

                      messenger.showSnackBar(const SnackBar(content: Text('Saving preferences and opening suggestions...')));

                      // Save in background and report result later
                      Future(() async {
                        try {
                          final user = await _authService.getLocalUser();
                          final userId = user?.id ?? 1;
                          await _apiService.savePreferences(userId, preference);
                          if (!mounted) return;
                          messenger.showSnackBar(const SnackBar(content: Text('Preferences saved')));
                        } catch (e) {
                          if (!mounted) return;
                          messenger.showSnackBar(SnackBar(content: Text('Error saving preferences: $e')));
                        }
                      });

                      // Build prototype suggestions locally (no network) and navigate immediately.
                      // Map mock restaurants/menu to MenuItem for display.
                      final List<MenuItem> proto = [];
                      int idCounter = 1;
                      // Import mock data dynamically to avoid further network reliance
                      for (final r in mockRestaurants) {
                        for (final f in r.menu) {
                          if (_budget > 0 && f.price > _budget) continue; // budget filter
                          // heuristic protein estimate from nutritionIndex
                          int proteinEstimate = 20;
                          final ni = f.nutritionIndex.toLowerCase();
                          if (ni.contains('high protein') || ni.contains('ultra')) proteinEstimate = 40;
                          if (ni.contains('protein')) proteinEstimate = 30;

                          proto.add(MenuItem(
                            id: idCounter++,
                            name: f.name,
                            restaurantName: r.name,
                            dietType: _selectedDietType.isNotEmpty ? _selectedDietType : f.nutritionIndex,
                            calories: f.calories,
                            price: f.price,
                            proteinGrams: proteinEstimate,
                            carbsLevel: 'MEDIUM',
                            fatLevel: 'LOW',
                            imageUrl: f.imageUrl,
                          ));
                        }
                      }

                      await navigator.maybePop();
                      await Future.delayed(const Duration(milliseconds: 150));
                      rootNavigator.push(MaterialPageRoute(builder: (ctx) => SuggestedMealsScreen(userId: 1, maxBudget: _budget, initialRecommendations: proto)));
                    },
                    child: const Text('Save & Find Meals', style: TextStyle(fontSize: 16, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }
}
// --- AUTOPILOT FORM END ---