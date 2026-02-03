import 'api_service.dart';
import 'error_handler_service.dart';

Future<Map<String, dynamic>?> loginUser(String email, String password) async {
  final ApiService api = ApiService();
  final ErrorHandlerService errorHandler = ErrorHandlerService();

  try {
    final response = await api.post(
      '/users/login',
      headers: {'Content-Type': 'application/json'},
      body: {'email': email, 'password': password},
      timeout: const Duration(seconds: 10),
    );

    final data = api.parseJsonResponse(response);
    
    if (data != null) {
      errorHandler.logInfo('Login response received');
      
      // Check if response contains token and user data (real backend response)
      if (data['token'] != null && data['user'] != null) {
        errorHandler.logInfo('Login successful - authenticated');
        return data; // Return the full response with token and user
      } 
      // Fallback for simple success message (mock backend)
      else if (data['message'] == 'Login successful') {
        errorHandler.logInfo('Login successful - mock response');
        // Return minimal user data for mock backend
        return {
          'user': {
            'id': 'temp_id',
            'email': email,
            'name': email.split('@')[0],
          }
        };
      }
    }
    
    return null;
  } catch (error, stackTrace) {
    errorHandler.logError(
      'Login failed',
      error: error,
      stackTrace: stackTrace,
    );
    rethrow;
  }
}

