enum BookingStatus {
  pending,
  confirmed,
  parcelReceived,
  collected,
  cancelled,
}

class ParcelBooking {
  final String id;
  final String ownerId; // Person who owns the parcel
  final String receiverId; // Person who will receive it
  final String availabilitySlotId;
  final DateTime bookingDate;
  final String parcelDescription;
  final String trackingNumber;
  final BookingStatus status;
  final DateTime? receivedAt;
  final DateTime? collectedAt;
  final String pickupAddress;
  final String? notes;

  ParcelBooking({
    required this.id,
    required this.ownerId,
    required this.receiverId,
    required this.availabilitySlotId,
    required this.bookingDate,
    required this.parcelDescription,
    required this.trackingNumber,
    this.status = BookingStatus.pending,
    this.receivedAt,
    this.collectedAt,
    required this.pickupAddress,
    this.notes,
  });

  String get statusText {
    switch (status) {
      case BookingStatus.pending:
        return 'Pending Confirmation';
      case BookingStatus.confirmed:
        return 'Confirmed - Awaiting Delivery';
      case BookingStatus.parcelReceived:
        return 'Parcel Received - Ready for Pickup';
      case BookingStatus.collected:
        return 'Collected';
      case BookingStatus.cancelled:
        return 'Cancelled';
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'ownerId': ownerId,
    'receiverId': receiverId,
    'availabilitySlotId': availabilitySlotId,
    'bookingDate': bookingDate.toIso8601String(),
    'parcelDescription': parcelDescription,
    'trackingNumber': trackingNumber,
    'status': status.name,
    'receivedAt': receivedAt?.toIso8601String(),
    'collectedAt': collectedAt?.toIso8601String(),
    'pickupAddress': pickupAddress,
    'notes': notes,
  };

  factory ParcelBooking.fromJson(Map<String, dynamic> json) => ParcelBooking(
    id: json['id'] as String,
    ownerId: json['ownerId'] as String,
    receiverId: json['receiverId'] as String,
    availabilitySlotId: json['availabilitySlotId'] as String,
    bookingDate: DateTime.parse(json['bookingDate'] as String),
    parcelDescription: json['parcelDescription'] as String,
    trackingNumber: json['trackingNumber'] as String,
    status: BookingStatus.values.firstWhere(
      (e) => e.name == json['status'],
      orElse: () => BookingStatus.pending,
    ),
    receivedAt: json['receivedAt'] != null ? DateTime.parse(json['receivedAt'] as String) : null,
    collectedAt: json['collectedAt'] != null ? DateTime.parse(json['collectedAt'] as String) : null,
    pickupAddress: json['pickupAddress'] as String,
    notes: json['notes'] as String?,
  );
}
