import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static String get apiBaseUrl => dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000';
  
  static bool get isProduction => apiBaseUrl.contains('https');
  
  // Add other configuration values as needed
  static const String appName = 'Parcel Buddy';
  static const String appVersion = '1.0.0';
}
