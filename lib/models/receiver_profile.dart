class ReceiverProfile {
  final String userId;
  final String name;
  final String email;
  final String? profileImage;
  final double averageRating;
  final int totalParcelsReceived;
  final String address;
  final double latitude;
  final double longitude;
  final double? distanceKm; // Distance from current user
  final List<String> availableDates; // Quick summary
  final int? availabilityId; // For booking

  ReceiverProfile({
    required this.userId,
    required this.name,
    required this.email,
    this.profileImage,
    this.averageRating = 0.0,
    this.totalParcelsReceived = 0,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.distanceKm,
    this.availableDates = const [],
    this.availabilityId,
  });

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'name': name,
    'email': email,
    'profileImage': profileImage,
    'averageRating': averageRating,
    'totalParcelsReceived': totalParcelsReceived,
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'distanceKm': distanceKm,
    'availableDates': availableDates,
    'availabilityId': availabilityId,
  };

  factory ReceiverProfile.fromJson(Map<String, dynamic> json) => ReceiverProfile(
    userId: json['userId'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    profileImage: json['profileImage'] as String?,
    averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0.0,
    totalParcelsReceived: json['totalParcelsReceived'] as int? ?? 0,
    address: json['address'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    distanceKm: (json['distanceKm'] as num?)?.toDouble(),
    availableDates: (json['availableDates'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList() ?? [],
  );
}
