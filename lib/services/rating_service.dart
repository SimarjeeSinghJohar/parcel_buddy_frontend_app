import 'api_service.dart';
import 'error_handler_service.dart';

Future<void> submitRating(String raterId, String ratedUserId, int score, String comment) async {
  final ApiService api = ApiService();
  final ErrorHandlerService errorHandler = ErrorHandlerService();

  try {
    await api.post(
      '/ratings/$raterId',
      body: {
        'ratedUserId': ratedUserId,
        'score': score,
        'comment': comment,
      },
    );
    
    errorHandler.logInfo('Rating submitted successfully');
  } catch (error, stackTrace) {
    errorHandler.logError(
      'Failed to submit rating',
      error: error,
      stackTrace: stackTrace,
    );
    rethrow;
  }
}
