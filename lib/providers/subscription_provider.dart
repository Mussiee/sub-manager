import 'package:flutter/material.dart';
import 'package:gym_subscription_app/models/subscription_model.dart';
import 'package:gym_subscription_app/models/payment_model.dart';
import 'package:gym_subscription_app/services/firestore_service.dart';
import 'package:gym_subscription_app/services/qr_service.dart';
import 'package:gym_subscription_app/utils/constants.dart';

class SubscriptionProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<SubscriptionModel> _subscriptions = [];
  List<PaymentModel> _payments = [];
  SubscriptionModel? _selectedSubscription;
  bool _isLoading = false;

  List<SubscriptionModel> get subscriptions => _subscriptions;
  List<SubscriptionModel> get activeSubscriptions =>
      _subscriptions.where((sub) => sub.status == SubscriptionStatus.active && sub.isActive).toList();
  List<SubscriptionModel> get expiredSubscriptions =>
      _subscriptions.where((sub) => sub.status == SubscriptionStatus.expired || sub.isExpired).toList();
  List<PaymentModel> get payments => _payments;
  SubscriptionModel? get selectedSubscription => _selectedSubscription;
  bool get isLoading => _isLoading;

  // Set selected subscription
  void setSelectedSubscription(SubscriptionModel? subscription) {
    _selectedSubscription = subscription;
    notifyListeners();
  }

  // Create subscription
  Future<String> createSubscription({
    required String userId,
    required String gymId,
    required String planId,
    required int durationDays,
    required double amount,
    String paymentMethod = 'cash',
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final now = DateTime.now();
      final qrToken = QRService.generateQRToken('temp', userId);

      // Create subscription
      final subscription = SubscriptionModel(
        subscriptionId: '',
        userId: userId,
        gymId: gymId,
        planId: planId,
        startDate: now,
        endDate: now.add(Duration(days: durationDays)),
        status: SubscriptionStatus.pending,
        qrToken: qrToken,
        createdAt: now,
      );

      final subscriptionId = await _firestoreService.createSubscription(subscription);

      // Regenerate QR token with actual subscription ID
      final finalQRToken = QRService.generateQRToken(subscriptionId, userId);
      await _firestoreService.updateSubscription(subscriptionId, {
        'qrToken': finalQRToken,
      });

      // Create payment record
      final payment = PaymentModel(
        paymentId: '',
        subscriptionId: subscriptionId,
        userId: userId,
        gymId: gymId,
        amount: amount,
        method: paymentMethod,
        status: PaymentStatus.pending,
        createdAt: now,
      );

      final paymentId = await _firestoreService.createPayment(payment);

      // Update subscription with payment ID
      await _firestoreService.updateSubscription(subscriptionId, {
        'paymentId': paymentId,
      });

      _isLoading = false;
      notifyListeners();

      return subscriptionId;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Activate subscription after payment
  Future<void> activateSubscription(String subscriptionId) async {
    try {
      await _firestoreService.updateSubscription(subscriptionId, {
        'status': SubscriptionStatus.active,
      });
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // Cancel subscription
  Future<void> cancelSubscription(String subscriptionId) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestoreService.updateSubscription(subscriptionId, {
        'status': SubscriptionStatus.cancelled,
      });

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Get subscription by ID
  Future<SubscriptionModel?> getSubscription(String subscriptionId) async {
    try {
      return await _firestoreService.getSubscription(subscriptionId);
    } catch (e) {
      rethrow;
    }
  }

  // Get subscription by QR token
  Future<SubscriptionModel?> getSubscriptionByQRToken(String qrToken) async {
    try {
      return await _firestoreService.getSubscriptionByQRToken(qrToken);
    } catch (e) {
      rethrow;
    }
  }

  // Load subscriptions by user
  void loadSubscriptionsByUser(String userId) {
    _firestoreService.getSubscriptionsByUser(userId).listen((subscriptions) {
      _subscriptions = subscriptions;
      notifyListeners();
    });
  }

  // Load subscriptions by gym
  void loadSubscriptionsByGym(String gymId) {
    _firestoreService.getSubscriptionsByGym(gymId).listen((subscriptions) {
      _subscriptions = subscriptions;
      notifyListeners();
    });
  }

  // Load payments by user
  void loadPaymentsByUser(String userId) {
    _firestoreService.getPaymentsByUser(userId).listen((payments) {
      _payments = payments;
      notifyListeners();
    });
  }

  // Complete payment
  Future<void> completePayment(String paymentId, String subscriptionId,
      {String? transactionId}) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Update payment status
      await _firestoreService.updatePayment(paymentId, {
        'status': PaymentStatus.completed,
        if (transactionId != null) 'transactionId': transactionId,
      });

      // Activate subscription
      await activateSubscription(subscriptionId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Log attendance
  Future<void> logAttendance({
    required String subscriptionId,
    required String userId,
    required String gymId,
    required String scannedBy,
    required String status,
  }) async {
    try {
      await _firestoreService.logAttendance(
        subscriptionId: subscriptionId,
        userId: userId,
        gymId: gymId,
        scannedBy: scannedBy,
        status: status,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Get attendance history
  Future<List<Map<String, dynamic>>> getAttendanceHistory(
      String subscriptionId) async {
    try {
      return await _firestoreService.getAttendanceBySubscription(subscriptionId);
    } catch (e) {
      rethrow;
    }
  }
}

