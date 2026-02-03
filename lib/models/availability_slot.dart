class AvailabilitySlot {
  final String id;
  final String userId;
  final DateTime startTime;
  final DateTime endTime;
  final String address;
  final double latitude;
  final double longitude;
  final bool isAvailable;
  final int maxParcels;
  final int currentParcels;

  AvailabilitySlot({
    required this.id,
    required this.userId,
    required this.startTime,
    required this.endTime,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.isAvailable = true,
    this.maxParcels = 5,
    this.currentParcels = 0,
  });

  bool get hasCapacity => currentParcels < maxParcels;

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'startTime': startTime.toIso8601String(),
    'endTime': endTime.toIso8601String(),
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'isAvailable': isAvailable,
    'maxParcels': maxParcels,
    'currentParcels': currentParcels,
  };

  factory AvailabilitySlot.fromJson(Map<String, dynamic> json) => AvailabilitySlot(
    id: json['id'] as String,
    userId: json['userId'] as String,
    startTime: DateTime.parse(json['startTime'] as String),
    endTime: DateTime.parse(json['endTime'] as String),
    address: json['address'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    isAvailable: json['isAvailable'] as bool? ?? true,
    maxParcels: json['maxParcels'] as int? ?? 5,
    currentParcels: json['currentParcels'] as int? ?? 0,
  );
}
