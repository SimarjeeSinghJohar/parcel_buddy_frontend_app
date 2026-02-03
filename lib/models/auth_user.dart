class AuthUser {
  final String id;
  final String email;
  final String name;
  final String? phone;
  final String? address;
  final String? city;
  final String? postalCode;
  final double? latitude;
  final double? longitude;
  final String? profileImage;
  final double? averageRating;
  final int? totalParcelsReceived;
  final String? token;
  
  // Verification fields
  final bool emailVerified;
  final bool phoneVerified;
  final String? verificationBadge; // 'none', 'email', 'phone', 'id'

  AuthUser({
    required this.id,
    required this.email,
    required this.name,
    this.phone,
    this.address,
    this.city,
    this.postalCode,
    this.latitude,
    this.longitude,
    this.profileImage,
    this.averageRating,
    this.totalParcelsReceived,
    this.token,
    this.emailVerified = false,
    this.phoneVerified = false,
    this.verificationBadge = 'none',
  });

  String get displayName => name;
  
  bool get isVerified => emailVerified && phoneVerified;
  
  String get fullAddress {
    if (address == null) return 'No address set';
    return [address, city, postalCode]
        .where((part) => part != null && part.isNotEmpty)
        .join(', ');
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'name': name,
    'phone': phone,
    'address': address,
    'city': city,
    'postalCode': postalCode,
    'latitude': latitude,
    'longitude': longitude,
    'profileImage': profileImage,
    'averageRating': averageRating,
    'totalParcelsReceived': totalParcelsReceived,
    'token': token,
    'emailVerified': emailVerified,
    'phoneVerified': phoneVerified,
    'verificationBadge': verificationBadge,
  };

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id'].toString(), // Convert int or String to String
    email: json['email'] as String,
    name: json['name'] as String? ?? json['displayName'] as String? ?? 'User',
    phone: json['phone']?.toString(), // Backend might send as int
    address: json['address'] as String?,
    city: json['city'] as String?,
    postalCode: json['postalCode'] as String?,
    latitude: _parseDouble(json['latitude']),
    longitude: _parseDouble(json['longitude']),
    profileImage: json['profileImage'] as String?,
    averageRating: _parseDouble(json['averageRating']),
    totalParcelsReceived: _parseInt(json['totalParcelsReceived']),
    token: json['token'] as String?,
    // Backend might send emailVerified or isVerified
    emailVerified: (json['emailVerified'] as bool?) ?? (json['isVerified'] as bool?) ?? false,
    phoneVerified: json['phoneVerified'] as bool? ?? false,
    verificationBadge: json['verificationBadge'] as String? ?? 'none',
  );
  
  // Helper method to parse double from various types
  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
  
  // Helper method to parse int from various types
  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is double) return value.toInt();
    return null;
  }
}
