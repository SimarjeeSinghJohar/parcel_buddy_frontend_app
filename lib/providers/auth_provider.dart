import 'package:flutter/foundation.dart';
import '../models/auth_user.dart';
import '../services/secure_storage_service.dart';
import '../services/login_user_service.dart';
import '../services/google_sign_in_service.dart';
import '../services/error_handler_service.dart';

class AuthProvider with ChangeNotifier {
  AuthUser? _user;
  bool _isLoading = false;
  String? _errorMessage;
  final ErrorHandlerService _errorHandler = ErrorHandlerService();
  
  final SecureStorageService _storage = SecureStorageService();
  final GoogleSignInService _googleSignIn = GoogleSignInService();

  AuthUser? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;
  /// Update phone verification status
  void updatePhoneVerified(bool verified) {
    if (_user == null) return;
    
    // Create updated user data
    final updatedUserData = {
      'id': _user!.id,
      'name': _user!.name,
      'email': _user!.email,
      'phone': _user!.phone,
      'latitude': _user!.latitude,
      'longitude': _user!.longitude,
      'city': _user!.city,
      'emailVerified': _user!.emailVerified,
      'phoneVerified': verified,
      'averageRating': _user!.averageRating,
      'token': _user!.token,
    };
    
    _user = AuthUser.fromJson(updatedUserData);
    
    // Save to storage
    _storage.saveUserData(updatedUserData);
    
    _errorHandler.logInfo('Phone verification status updated');
    notifyListeners();
  }
  /// Refresh user data from backend
  Future<void> refreshUserData() async {
    if (_user == null) return;
    
    try {
      // TODO: Call backend API to get fresh user data
      // For now, just reload from storage
      final userData = await _storage.getUserData();
      if (userData != null) {
        _user = AuthUser.fromJson(userData);
        notifyListeners();
      }
    } catch (error, stackTrace) {
      _errorHandler.logWarning(
        'Failed to refresh user data',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      // Try to restore session from secure storage
      final userData = await _storage.getUserData();
      if (userData != null) {
        _user = AuthUser.fromJson(userData);
        _errorHandler.logInfo('Session restored successfully');
      }
    } catch (error, stackTrace) {
      _errorMessage = 'Failed to restore session';
      _errorHandler.logError(
        'Failed to initialize auth',
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final loginResponse = await loginUser(email, password);
      _errorHandler.logInfo('Login response received');
      
      if (loginResponse != null && loginResponse['user'] != null) {
        // Merge token from response root into user object
        final userData = Map<String, dynamic>.from(loginResponse['user']);
        if (loginResponse['token'] != null) {
          userData['token'] = loginResponse['token'];
        }
        
        _user = AuthUser.fromJson(userData);
        _errorHandler.logInfo('User authenticated successfully');
        
        await _storage.saveUserData(_user!.toJson());
        
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Invalid credentials';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (error, stackTrace) {
      _errorHandler.logError(
        'Login failed',
        error: error,
        stackTrace: stackTrace,
      );
      _errorMessage = _errorHandler.handleApiError(error, context: 'login');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> loginWithGoogle() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _googleSignIn.signInWithGoogle();
      if (success) {
        // In production, get user data from backend after Google sign-in
        _user = AuthUser(
          id: 'temp_google_id',
          email: 'google_user@example.com', // Should come from backend
          name: 'Google User',
        );
        await _storage.saveUserData(_user!.toJson());
        _isLoading = false;
        notifyListeners();
        _errorHandler.logInfo('Google sign-in successful');
        return true;
      } else {
        _errorMessage = 'Google sign-in failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (error, stackTrace) {
      _errorHandler.logError(
        'Google sign-in failed',
        error: error,
        stackTrace: stackTrace,
      );
      _errorMessage = _errorHandler.handleApiError(error, context: 'Google sign-in');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _errorHandler.logInfo('User logout initiated');
    
    // Clear storage
    try {
      await _storage.clearUserData();
    } catch (error, stackTrace) {
      _errorHandler.logWarning(
        'Failed to clear storage during logout',
        error: error,
        stackTrace: stackTrace,
      );
    }
    
    // Clear in-memory user data
    _user = null;
    _errorMessage = null;
    _isLoading = false;
    
    // Notify listeners to rebuild UI
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
