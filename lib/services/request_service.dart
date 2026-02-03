import 'dart:convert';
import 'package:http/http.dart' as http;
import 'logging_service.dart';
import '../config/app_config.dart';

Future<bool> createDeliveryRequest(
  String senderName,
  String senderId,
  String receiverName,
  String receiverId,
  String parcelDetails,
) async {
  final url = Uri.parse('${AppConfig.apiBaseUrl}/requests');

  try {
    final response = await http.post(
      url,
      headers: {'pe': 'application/json'},
      body: jsonEncode({
        'senderName': senderName,
        'senderId': senderId,
        'receiverName': receiverName,
        'receiverId': receiverId,
        'parcelDetails': parcelDetails,
      }),
    );

    if (response.statusCode == 201) {
      return true;
    } else {
      logger.e('Error: ${response.body}');
      return false;
    }
  } catch (e) {
    logger.e('Exception: $e');
    return false;
  }
}
