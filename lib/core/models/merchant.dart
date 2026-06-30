import 'package:flutter/foundation.dart';

@immutable
class Merchant {
  const Merchant({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.earnRate,
    required this.openingHours,
    this.phoneNumber,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String address;
  final String city;
  final double latitude;
  final double longitude;
  final double earnRate;
  final String openingHours;
  final String? phoneNumber;
  final String? imageUrl;

  Merchant copyWith({
    String? id,
    String? name,
    String? address,
    String? city,
    double? latitude,
    double? longitude,
    double? earnRate,
    String? openingHours,
    String? phoneNumber,
    bool clearPhoneNumber = false,
    String? imageUrl,
    bool clearImageUrl = false,
  }) {
    return Merchant(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      city: city ?? this.city,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      earnRate: earnRate ?? this.earnRate,
      openingHours: openingHours ?? this.openingHours,
      phoneNumber: clearPhoneNumber ? null : phoneNumber ?? this.phoneNumber,
      imageUrl: clearImageUrl ? null : imageUrl ?? this.imageUrl,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'name': name,
    'address': address,
    'city': city,
    'latitude': latitude,
    'longitude': longitude,
    'earnRate': earnRate,
    'openingHours': openingHours,
    'phoneNumber': phoneNumber,
    'imageUrl': imageUrl,
  };

  factory Merchant.fromJson(Map<String, Object?> json) {
    return Merchant(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      earnRate: (json['earnRate'] as num?)?.toDouble() ?? 0,
      openingHours: json['openingHours'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String?,
      imageUrl: json['imageUrl'] as String?,
    );
  }
}
