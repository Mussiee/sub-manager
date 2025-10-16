import 'package:cloud_firestore/cloud_firestore.dart';

class SubscriptionPlanModel {
  final String planId;
  final String gymId;
  final String name;
  final int durationDays;
  final double price;
  final String? description;
  final bool isActive;
  final DateTime createdAt;

  SubscriptionPlanModel({
    required this.planId,
    required this.gymId,
    required this.name,
    required this.durationDays,
    required this.price,
    this.description,
    this.isActive = true,
    required this.createdAt,
  });

  // Convert SubscriptionPlanModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'gymId': gymId,
      'name': name,
      'durationDays': durationDays,
      'price': price,
      'description': description,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create SubscriptionPlanModel from Firestore document
  factory SubscriptionPlanModel.fromMap(Map<String, dynamic> map, String documentId) {
    return SubscriptionPlanModel(
      planId: documentId,
      gymId: map['gymId'] ?? '',
      name: map['name'] ?? '',
      durationDays: map['durationDays'] ?? 0,
      price: (map['price'] ?? 0).toDouble(),
      description: map['description'],
      isActive: map['isActive'] ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Create a copy of SubscriptionPlanModel with updated fields
  SubscriptionPlanModel copyWith({
    String? planId,
    String? gymId,
    String? name,
    int? durationDays,
    double? price,
    String? description,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return SubscriptionPlanModel(
      planId: planId ?? this.planId,
      gymId: gymId ?? this.gymId,
      name: name ?? this.name,
      durationDays: durationDays ?? this.durationDays,
      price: price ?? this.price,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

