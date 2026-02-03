import 'dart:convert';
import 'package:http/http.dart' as http;
import 'logging_service.dart';
import '../config/app_config.dart';

Future<bool> registerUser({
  required String name,
  required String email,
  required String phone,
  required String address,
  required String city,
  required String postalCode,
  required String password,
}) async {
  final url = Uri.parse('${AppConfig.apiBaseUrl}/users/register');

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
        'city': city,
        'postalCode': postalCode,
        'password': password,
      }),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      logger.i('User registered successfully');
      return true;
    } else {
      logger.e('Registration error: ${response.body}');
      return false;
    }
  } catch (e) {
    logger.e('Registration exception: $e');
    return false;
  }
}
