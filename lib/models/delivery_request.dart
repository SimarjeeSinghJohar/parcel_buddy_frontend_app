class DeliveryRequest {
  final String senderId;
  final String receiverId;
  final String parcelDetails;
  final String senderName;
  final String receiverName;

  DeliveryRequest({
    required this.senderName,
    required this.senderId,
    required this.receiverName,
    required this.receiverId,
    required this.parcelDetails,
  });
}
