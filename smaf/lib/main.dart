// FILE: lib/main.dart
// PURPOSE: This is the main entry point of the Food Buggy application.
// It sets up the global theme and routes to the initial Home Screen/AuthScreen.

import 'package:flutter/material.dart';
import 'screens/home_screen.dart'; // Importing our modular home screen
import 'screens/auth_screen.dart'; // Importing auth screen
import 'services/auth_service.dart'; // Importing auth service

// --- MAIN FUNCTION START ---
void main() {
  runApp(const FoodBuggyApp());
}
// --- MAIN FUNCTION END ---

// --- APP ROOT WIDGET START ---
class FoodBuggyApp extends StatelessWidget {
  const FoodBuggyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Buggy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepOrange, // Zomato/Swiggy style color
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      home: const HomeScreen(),
      routes: {
        '/home': (context) => const HomeScreen(),
        '/auth': (context) => AuthScreen(),
      },
    );
  }
}
// --- APP ROOT WIDGET END ---

// --- AUTH WRAPPER WIDGET START ---
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  late Future<bool> _isLoggedInFuture;
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _isLoggedInFuture = _authService.isLoggedIn();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _isLoggedInFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasData && snapshot.data == true) {
          return const HomeScreen();
        } else {
          return AuthScreen();
        }
      },
    );
  }
}
// --- AUTH WRAPPER WIDGET END ---