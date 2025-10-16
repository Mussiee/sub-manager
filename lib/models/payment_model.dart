import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentModel {
  final String paymentId;
  final String subscriptionId;
  final String userId;
  final String gymId;
  final double amount;
  final String method;
  final String? transactionId;
  final String status; // 'pending', 'completed', 'failed'
  final DateTime createdAt;

  PaymentModel({
    required this.paymentId,
    required this.subscriptionId,
    required this.userId,
    required this.gymId,
    required this.amount,
    required this.method,
    this.transactionId,
    required this.status,
    required this.createdAt,
  });

  // Convert PaymentModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'subscriptionId': subscriptionId,
      'userId': userId,
      'gymId': gymId,
      'amount': amount,
      'method': method,
      'transactionId': transactionId,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create PaymentModel from Firestore document
  factory PaymentModel.fromMap(Map<String, dynamic> map, String documentId) {
    return PaymentModel(
      paymentId: documentId,
      subscriptionId: map['subscriptionId'] ?? '',
      userId: map['userId'] ?? '',
      gymId: map['gymId'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      method: map['method'] ?? '',
      transactionId: map['transactionId'],
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Create a copy of PaymentModel with updated fields
  PaymentModel copyWith({
    String? paymentId,
    String? subscriptionId,
    String? userId,
    String? gymId,
    double? amount,
    String? method,
    String? transactionId,
    String? status,
    DateTime? createdAt,
  }) {
    return PaymentModel(
      paymentId: paymentId ?? this.paymentId,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      userId: userId ?? this.userId,
      gymId: gymId ?? this.gymId,
      amount: amount ?? this.amount,
      method: method ?? this.method,
      transactionId: transactionId ?? this.transactionId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

