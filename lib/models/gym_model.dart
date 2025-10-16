import 'package:cloud_firestore/cloud_firestore.dart';

class GymModel {
  final String gymId;
  final String ownerId;
  final String name;
  final String? description;
  final String? logoUrl;
  final GeoPoint? location;
  final String address;
  final String? openingTime;
  final String? closingTime;
  final String category;
  final bool isActive;
  final DateTime createdAt;

  GymModel({
    required this.gymId,
    required this.ownerId,
    required this.name,
    this.description,
    this.logoUrl,
    this.location,
    required this.address,
    this.openingTime,
    this.closingTime,
    this.category = 'gym',
    this.isActive = true,
    required this.createdAt,
  });

  // Convert GymModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'name': name,
      'description': description,
      'logoUrl': logoUrl,
      'location': location,
      'address': address,
      'openingTime': openingTime,
      'closingTime': closingTime,
      'category': category,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create GymModel from Firestore document
  factory GymModel.fromMap(Map<String, dynamic> map, String documentId) {
    return GymModel(
      gymId: documentId,
      ownerId: map['ownerId'] ?? '',
      name: map['name'] ?? '',
      description: map['description'],
      logoUrl: map['logoUrl'],
      location: map['location'] as GeoPoint?,
      address: map['address'] ?? '',
      openingTime: map['openingTime'],
      closingTime: map['closingTime'],
      category: map['category'] ?? 'gym',
      isActive: map['isActive'] ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Create a copy of GymModel with updated fields
  GymModel copyWith({
    String? gymId,
    String? ownerId,
    String? name,
    String? description,
    String? logoUrl,
    GeoPoint? location,
    String? address,
    String? openingTime,
    String? closingTime,
    String? category,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return GymModel(
      gymId: gymId ?? this.gymId,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      description: description ?? this.description,
      logoUrl: logoUrl ?? this.logoUrl,
      location: location ?? this.location,
      address: address ?? this.address,
      openingTime: openingTime ?? this.openingTime,
      closingTime: closingTime ?? this.closingTime,
      category: category ?? this.category,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

