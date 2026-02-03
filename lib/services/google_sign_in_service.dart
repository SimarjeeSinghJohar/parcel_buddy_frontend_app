import 'dart:convert';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'logging_service.dart';
import '../config/app_config.dart';

class GoogleSignInService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  Future<bool> signInWithGoogle() async {
    try {
      // Trigger the Google Sign-In flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        // User cancelled the sign-in
        logger.w('Google Sign-In cancelled by user');
        return false;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      
      logger.i('Google Sign-In successful for: ${googleUser.email}');
      logger.i('ID Token: ${googleAuth.idToken}');

      // Send the ID token to your backend for verification
      final success = await _sendTokenToBackend(
        googleAuth.idToken,
        googleUser.email,
        googleUser.displayName ?? '',
      );

      return success;
    } catch (e) {
      logger.e('Error during Google Sign-In: $e');
      return false;
    }
  }

  Future<bool> _sendTokenToBackend(String? idToken, String email, String displayName) async {
    if (idToken == null) {
      logger.e('ID Token is null');
      return false;
    }

    final url = Uri.parse('${AppConfig.apiBaseUrl}/users/google-login');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'idToken': idToken,
          'email': email,
          'displayName': displayName,
        }),
      );

      logger.i('Backend response status: ${response.statusCode}');
      logger.i('Backend response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['message'] == 'Login successful' || data['success'] == true) {
          return true;
        } else {
          logger.e('Unexpected response: ${data.toString()}');
          return false;
        }
      } else {
        logger.e('Backend error: ${response.body}');
        return false;
      }
    } catch (e) {
      logger.e('Error sending token to backend: $e');
      return false;
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    logger.i('User signed out from Google');
  }
}
