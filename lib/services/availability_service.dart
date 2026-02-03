import 'api_service.dart';
import 'error_handler_service.dart';

class AvailabilityService {
  final ApiService _api = ApiService();
  final ErrorHandlerService _errorHandler = ErrorHandlerService();

  /// Create availability slot
  Future<Map<String, dynamic>?> createAvailability({
    required String token,
    required String userId,
    required String name,
    required DateTime date,
    required String startTime,
    required String endTime,
    required String address,
    required int maxParcels,
    required double latitude,
    required double longitude,
  }) async {
    try {
      // Parse time strings and create full datetime objects
      final startParts = startTime.split(':');
      final endParts = endTime.split(':');
      
      final startDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        int.parse(startParts[0]),
        int.parse(startParts[1]),
      );
      
      final endDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        int.parse(endParts[0]),
        int.parse(endParts[1]),
      );
      
      // Parse userId to int if it's a string number
      int userIdInt;
      try {
        userIdInt = int.parse(userId);
      } catch (e) {
        _errorHandler.logWarning('Invalid userId format', error: e);
        return null;
      }
      
      final requestBody = {
        'userId': userIdInt,
        'name': name,
        'startTime': startDateTime.toIso8601String(),
        'endTime': endDateTime.toIso8601String(),
        'address': address,
        'maxParcels': maxParcels,
        'latitude': latitude,
        'longitude': longitude,
      };
      
      _errorHandler.logInfo('Creating availability slot');
      
      final response = await _api.post(
        '/api/availability',
        headers: _api.buildHeaders(token: token),
        body: requestBody,
      );

      return _api.parseJsonResponse(response);
    } catch (error, stackTrace) {
      _errorHandler.logError(
        'Failed to create availability',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Get all available slots
  Future<List<Map<String, dynamic>>> getAvailableSlots() async {
    try {
      final response = await _api.get('/api/availability');
      final data = _api.parseJsonResponse(response);

      if (data != null && data['success'] == true && data['data'] != null) {
        return List<Map<String, dynamic>>.from(data['data']);
      }
      
      return [];
    } catch (error, stackTrace) {
      _errorHandler.logError(
        'Failed to fetch available slots',
        error: error,
        stackTrace: stackTrace,
      );
      return [];
    }
  }

  /// Get availability slots for specific user
  Future<List<Map<String, dynamic>>> getUserAvailability(String userId) async {
    try {
      final response = await _api.get('/api/availability/user/$userId');
      final data = _api.parseJsonResponse(response);

      if (data != null && data['success'] == true && data['data'] != null) {
        return List<Map<String, dynamic>>.from(data['data']);
      }
      
      return [];
    } catch (error, stackTrace) {
      _errorHandler.logError(
        'Failed to fetch user availability',
        error: error,
        stackTrace: stackTrace,
      );
      return [];
    }
  }

  /// Update availability slot
  Future<bool> updateAvailability({
    required String token,
    required int slotId,
    DateTime? date,
    String? startTime,
    String? endTime,
    String? address,
    int? maxParcels,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (date != null) body['date'] = date.toIso8601String().split('T')[0];
      if (startTime != null) body['startTime'] = startTime;
      if (endTime != null) body['endTime'] = endTime;
      if (address != null) body['address'] = address;
      if (maxParcels != null) body['maxParcels'] = maxParcels;
      
      await _api.put(
        '/api/availability/$slotId',
        headers: _api.buildHeaders(token: token),
        body: body,
      );

      return true;
    } catch (error, stackTrace) {
      _errorHandler.logError(
        'Failed to update availability',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  /// Delete availability slot
  Future<bool> deleteAvailability({
    required String token,
    required int slotId,
  }) async {
    try {
      await _api.delete(
        '/api/availability/$slotId',
        headers: _api.buildHeaders(token: token, includeContentType: false),
      );

      return true;
    } catch (error, stackTrace) {
      _errorHandler.logError(
        'Failed to delete availability',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }
}
