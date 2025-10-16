import 'package:cloud_firestore/cloud_firestore.dart';

class SubscriptionModel {
  final String subscriptionId;
  final String userId;
  final String gymId;
  final String planId;
  final DateTime startDate;
  final DateTime endDate;
  final String status; // 'active', 'expired', 'cancelled', 'pending'
  final String qrToken;
  final String? paymentId;
  final DateTime createdAt;

  SubscriptionModel({
    required this.subscriptionId,
    required this.userId,
    required this.gymId,
    required this.planId,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.qrToken,
    this.paymentId,
    required this.createdAt,
  });

  // Check if subscription is active
  bool get isActive => status == 'active' && DateTime.now().isBefore(endDate);

  // Check if subscription is expired
  bool get isExpired => DateTime.now().isAfter(endDate);

  // Get days remaining
  int get daysRemaining {
    if (isExpired) return 0;
    return endDate.difference(DateTime.now()).inDays;
  }

  // Convert SubscriptionModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'gymId': gymId,
      'planId': planId,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'status': status,
      'qrToken': qrToken,
      'paymentId': paymentId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create SubscriptionModel from Firestore document
  factory SubscriptionModel.fromMap(Map<String, dynamic> map, String documentId) {
    return SubscriptionModel(
      subscriptionId: documentId,
      userId: map['userId'] ?? '',
      gymId: map['gymId'] ?? '',
      planId: map['planId'] ?? '',
      startDate: (map['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endDate: (map['endDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: map['status'] ?? 'pending',
      qrToken: map['qrToken'] ?? '',
      paymentId: map['paymentId'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Create a copy of SubscriptionModel with updated fields
  SubscriptionModel copyWith({
    String? subscriptionId,
    String? userId,
    String? gymId,
    String? planId,
    DateTime? startDate,
    DateTime? endDate,
    String? status,
    String? qrToken,
    String? paymentId,
    DateTime? createdAt,
  }) {
    return SubscriptionModel(
      subscriptionId: subscriptionId ?? this.subscriptionId,
      userId: userId ?? this.userId,
      gymId: gymId ?? this.gymId,
      planId: planId ?? this.planId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      qrToken: qrToken ?? this.qrToken,
      paymentId: paymentId ?? this.paymentId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

