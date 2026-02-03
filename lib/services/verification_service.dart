import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import '../config/app_config.dart';

class VerificationService {
  final Logger _logger = Logger();

  /// Send email verification link
  Future<void> sendEmailVerification(String email) async {
    try {
      final url = Uri.parse('${AppConfig.apiBaseUrl}/auth/send-email-verification');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );

      if (response.statusCode == 200) {
        _logger.i('Email verification sent to $email');
      } else {
        final errorBody = jsonDecode(response.body);
        final error = errorBody['message'] ?? 'Failed to send verification email';
        
        // If already verified, treat as success
        if (error.toString().contains('already verified')) {
          _logger.i('Email already verified: $email');
          return; // Don't throw error
        }
        
        _logger.e('Email verification failed: $error');
        throw Exception(error);
      }
    } catch (e) {
      // If error contains "already verified", don't throw
      if (e.toString().contains('already verified')) {
        _logger.i('Email already verified');
        return;
      }
      _logger.e('Error sending email verification: $e');
      throw Exception('Failed to send verification email. Please try again.');
    }
  }

  /// Check if email is verified
  Future<bool> checkEmailVerification({String? token}) async {
    try {
      final url = Uri.parse('${AppConfig.apiBaseUrl}/auth/check-email-verification');
      final headers = <String, String>{'Content-Type': 'application/json'};
      
      // Add JWT token if provided
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
      
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final isVerified = data['verified'] as bool;
        _logger.i('Email verification status: $isVerified');
        return isVerified;
      } else {
        _logger.e('Failed to check email verification: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      _logger.e('Error checking email verification: $e');
      return false;
    }
  }

  /// Send phone OTP
  Future<void> sendPhoneOTP(String phoneNumber) async {
    try {
      final url = Uri.parse('${AppConfig.apiBaseUrl}/auth/send-phone-otp');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phoneNumber': phoneNumber}),
      );
      

      if (response.statusCode == 200) {
        _logger.i('OTP sent to $phoneNumber');
      } else {
        final error = jsonDecode(response.body)['message'] ?? 'Failed to send OTP';
        _logger.e('OTP send failed: $error');
        throw Exception(error);
      }
    } catch (e) {
      _logger.e('Error sending phone OTP: $e');
      throw Exception('Failed to send OTP. Please try again.');
    }
  }

  /// Verify phone OTP
  Future<bool> verifyPhoneOTP(String phoneNumber, String otp, {String? token}) async {
    try {
      final url = Uri.parse('${AppConfig.apiBaseUrl}/auth/verify-phone-otp');
      final headers = <String, String>{'Content-Type': 'application/json'};
      
      // Add JWT token if provided
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
      
      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode({
          'phoneNumber': phoneNumber,
          'otp': otp,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final isValid = data['valid'] as bool;
        _logger.i('OTP verification: $isValid');
        return isValid;
      } else {
        final error = jsonDecode(response.body)['message'] ?? 'Invalid OTP';
        _logger.e('OTP verification failed: $error');
        return false;
      }
    } catch (e) {
      _logger.e('Error verifying phone OTP: $e');
      throw Exception('Failed to verify OTP. Please try again.');
    }
  }

  /// Verify reCAPTCHA token
  Future<bool> verifyRecaptcha(String token) async {
    try {
      final url = Uri.parse('${AppConfig.apiBaseUrl}/auth/verify-recaptcha');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'token': token}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final isValid = data['valid'] as bool;
        _logger.i('reCAPTCHA verification: $isValid');
        return isValid;
      } else {
        _logger.e('reCAPTCHA verification failed');
        return false;
      }
    } catch (e) {
      _logger.e('Error verifying reCAPTCHA: $e');
      return false;
    }
  }

  /// Request ID verification (upload government ID)
  Future<void> requestIDVerification(String userId, String idImagePath) async {
    try {
      final url = Uri.parse('${AppConfig.apiBaseUrl}/verification/id');
      final request = http.MultipartRequest('POST', url);
      
      request.fields['userId'] = userId;
      request.files.add(await http.MultipartFile.fromPath('idImage', idImagePath));

      final response = await request.send();

      if (response.statusCode == 200) {
        _logger.i('ID verification request submitted');
      } else {
        throw Exception('Failed to upload ID for verification');
      }
    } catch (e) {
      _logger.e('Error requesting ID verification: $e');
      throw Exception('Failed to upload ID. Please try again.');
    }
  }

  /// Get verification status for a user
  Future<Map<String, dynamic>> getVerificationStatus(String userId) async {
    try {
      final url = Uri.parse('${AppConfig.apiBaseUrl}/verification/status/$userId');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _logger.i('Verification status retrieved for user $userId');
        return data;
      } else {
        throw Exception('Failed to get verification status');
      }
    } catch (e) {
      _logger.e('Error getting verification status: $e');
      throw Exception('Failed to load verification status');
    }
  }
}
