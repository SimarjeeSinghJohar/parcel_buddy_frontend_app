import 'package:flutter/material.dart';

class AppRoutes {
  static const String login = '/';
  static const String home = '/home';
  static const String createRequest = '/create-request';
  static const String rating = '/rating';
  
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        // Login screen is handled in main.dart based on auth state
        return MaterialPageRoute(builder: (_) => Container());
      case home:
        // Import statements are in the respective files
        return MaterialPageRoute(
          builder: (_) => Container(), // HomeScreen will be imported
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('Route ${settings.name} not found'),
            ),
          ),
        );
    }
  }
}
