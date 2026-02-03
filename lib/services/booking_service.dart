import 'api_service.dart';
import 'error_handler_service.dart';

class BookingService {
  final ApiService _api = ApiService();
  final ErrorHandlerService _errorHandler = ErrorHandlerService();

  /// Search for available receivers
  Future<List<Map<String, dynamic>>> searchReceivers({
    required double latitude,
    required double longitude,
    double radius = 10.0,
    double? minRating,
    bool? availableToday,
  }) async {
    try {
      final queryParams = {
        'lat': latitude.toString(),
        'lng': longitude.toString(),
        'radius': radius.toString(),
        if (minRating != null) 'minRating': minRating.toString(),
        if (availableToday != null) 'availableToday': availableToday.toString(),
      };

      final endpoint = '/api/receivers?${Uri(queryParameters: queryParams).query}';
      _errorHandler.logInfo('Searching for receivers');
      
      final response = await _api.get(endpoint);
      final data = _api.parseJsonResponse(response);
        
      if (data != null && data['success'] == true && data['data'] != null) {
        return List<Map<String, dynamic>>.from(data['data']);
      }
      
      return [];
    } catch (error, stackTrace) {
      _errorHandler.logError(
        'Failed to search receivers',
        error: error,
        stackTrace: stackTrace,
      );
      return [];
    }
  }

  /// Get receiver profile by userId
  Future<Map<String, dynamic>?> getReceiverProfile({
    required int userId,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final queryParams = {
        if (latitude != null) 'lat': latitude.toString(),
        if (longitude != null) 'lng': longitude.toString(),
      };

      final query = queryParams.isEmpty ? '' : '?${Uri(queryParameters: queryParams).query}';
      final response = await _api.get('/api/receivers/$userId$query');
      final data = _api.parseJsonResponse(response);

      if (data != null && data['success'] == true && data['data'] != null) {
        return data['data'] as Map<String, dynamic>;
      }
      
      return null;
    } catch (error, stackTrace) {
      _errorHandler.logError(
        'Failed to fetch receiver profile',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Get receiver reviews
  Future<List<Map<String, dynamic>>> getReceiverReviews(int userId) async {
    try {
      final response = await _api.get('/api/receivers/$userId/reviews');
      final data = _api.parseJsonResponse(response);

      if (data != null && data['success'] == true && data['data'] != null) {
        return List<Map<String, dynamic>>.from(data['data']);
      }
      
      return [];
    } catch (error, stackTrace) {
      _errorHandler.logError(
        'Failed to fetch receiver reviews',
        error: error,
        stackTrace: stackTrace,
      );
      return [];
    }
  }

  /// Create a new booking
  Future<Map<String, dynamic>?> createBooking({
    required String token,
    required int ownerId,
    required int receiverId,
    required String parcelDescription,
    required String bookingDate,
    required String pickupAddress,
  }) async {
    try {
      final requestBody = {
        'ownerId': ownerId,
        'receiverId': receiverId,
        'parcelDescription': parcelDescription,
        'bookingDate': bookingDate,
        'pickupAddress': pickupAddress,
      };
      
      _errorHandler.logInfo('Creating new booking');
      
      final response = await _api.post(
        '/api/bookings',
        headers: _api.buildHeaders(token: token),
        body: requestBody,
      );

      return _api.parseJsonResponse(response);
    } catch (error, stackTrace) {
      _errorHandler.logError(
        'Failed to create booking',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Get user's bookings
  Future<List<Map<String, dynamic>>> getBookings({
    required String token,
    String? role, // 'owner' or 'receiver'
  }) async {
    try {
      final queryParams = role != null ? {'role': role} : <String, String>{};
      final query = queryParams.isEmpty ? '' : '?${Uri(queryParameters: queryParams).query}';
      
      _errorHandler.logInfo('Fetching bookings');
      
      final response = await _api.get(
        '/api/bookings$query',
        headers: _api.buildHeaders(token: token, includeContentType: false),
      );

      final data = _api.parseJsonResponse(response);
      if (data != null && data['success'] == true && data['data'] != null) {
        return List<Map<String, dynamic>>.from(data['data']);
      }
      
      return [];
    } catch (error, stackTrace) {
      _errorHandler.logError(
        'Failed to fetch bookings',
        error: error,
        stackTrace: stackTrace,
      );
      return [];
    }
  }

  /// Get booking by ID
  Future<Map<String, dynamic>?> getBookingById({
    required String token,
    required int bookingId,
  }) async {
    try {
      final response = await _api.get(
        '/api/bookings/$bookingId',
        headers: _api.buildHeaders(token: token, includeContentType: false),
      );

      final data = _api.parseJsonResponse(response);
      if (data != null && data['success'] == true && data['data'] != null) {
        return data['data'] as Map<String, dynamic>;
      }
      
      return null;
    } catch (error, stackTrace) {
      _errorHandler.logError(
        'Failed to fetch booking details',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Update booking status
  Future<Map<String, dynamic>?> updateBookingStatus({
    required String token,
    required int bookingId,
    required String status,
    String? notes,
  }) async {
    try {
      final requestBody = {
        'status': status,
        if (notes != null) 'notes': notes,
      };
      
      _errorHandler.logInfo('Updating booking status');
      
      final response = await _api.put(
        '/api/bookings/$bookingId/status',
        headers: _api.buildHeaders(token: token),
        body: requestBody,
      );

      return _api.parseJsonResponse(response);
    } catch (error, stackTrace) {
      _errorHandler.logError(
        'Failed to update booking status',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Confirm booking
  Future<Map<String, dynamic>?> confirmBooking({
    required String token,
    required int bookingId,
  }) async {
    try {
      final response = await _api.post(
        '/api/bookings/$bookingId/confirm',
        headers: _api.buildHeaders(token: token, includeContentType: false),
      );

      return _api.parseJsonResponse(response);
    } catch (error, stackTrace) {
      _errorHandler.logError(
        'Failed to confirm booking',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Mark parcel as received
  Future<Map<String, dynamic>?> markParcelReceived({
    required String token,
    required int bookingId,
  }) async {
    try {
      final response = await _api.post(
        '/api/bookings/$bookingId/received',
        headers: _api.buildHeaders(token: token, includeContentType: false),
      );

      return _api.parseJsonResponse(response);
    } catch (error, stackTrace) {
      _errorHandler.logError(
        'Failed to mark parcel as received',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Mark parcel as collected
  Future<Map<String, dynamic>?> markParcelCollected({
    required String token,
    required int bookingId,
  }) async {
    try {
      final response = await _api.post(
        '/api/bookings/$bookingId/collected',
        headers: _api.buildHeaders(token: token, includeContentType: false),
      );

      return _api.parseJsonResponse(response);
    } catch (error, stackTrace) {
      _errorHandler.logError(
        'Failed to mark parcel as collected',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }
}
