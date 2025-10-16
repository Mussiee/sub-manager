import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gym_subscription_app/models/user_model.dart';
import 'package:gym_subscription_app/models/gym_model.dart';
import 'package:gym_subscription_app/models/subscription_model.dart';
import 'package:gym_subscription_app/models/subscription_plan_model.dart';
import 'package:gym_subscription_app/models/payment_model.dart';
import 'package:gym_subscription_app/utils/constants.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ============ User Operations ============

  // Create user document
  Future<void> createUser(UserModel user) async {
    await _db
        .collection(FirestoreCollections.users)
        .doc(user.uid)
        .set(user.toMap());
  }

  // Get user by ID
  Future<UserModel?> getUser(String uid) async {
    final doc =
        await _db.collection(FirestoreCollections.users).doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  // Update user
  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _db.collection(FirestoreCollections.users).doc(uid).update(data);
  }

  // Delete user
  Future<void> deleteUser(String uid) async {
    await _db.collection(FirestoreCollections.users).doc(uid).delete();
  }

  // ============ Gym Operations ============

  // Create gym
  Future<String> createGym(GymModel gym) async {
    final docRef =
        await _db.collection(FirestoreCollections.gyms).add(gym.toMap());
    return docRef.id;
  }

  // Get gym by ID
  Future<GymModel?> getGym(String gymId) async {
    final doc =
        await _db.collection(FirestoreCollections.gyms).doc(gymId).get();
    if (doc.exists) {
      return GymModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  // Get gyms by owner ID
  Stream<List<GymModel>> getGymsByOwner(String ownerId) {
    return _db
        .collection(FirestoreCollections.gyms)
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => GymModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Get all active gyms
  Stream<List<GymModel>> getAllActiveGyms() {
    return _db
        .collection(FirestoreCollections.gyms)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => GymModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Update gym
  Future<void> updateGym(String gymId, Map<String, dynamic> data) async {
    await _db.collection(FirestoreCollections.gyms).doc(gymId).update(data);
  }

  // Delete gym
  Future<void> deleteGym(String gymId) async {
    await _db.collection(FirestoreCollections.gyms).doc(gymId).delete();
  }

  // ============ Subscription Plan Operations ============

  // Create subscription plan
  Future<String> createSubscriptionPlan(SubscriptionPlanModel plan) async {
    final docRef = await _db
        .collection(FirestoreCollections.subscriptionPlans)
        .add(plan.toMap());
    return docRef.id;
  }

  // Get plans by gym ID
  Stream<List<SubscriptionPlanModel>> getPlansByGym(String gymId) {
    return _db
        .collection(FirestoreCollections.subscriptionPlans)
        .where('gymId', isEqualTo: gymId)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SubscriptionPlanModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Get plan by ID
  Future<SubscriptionPlanModel?> getPlan(String planId) async {
    final doc = await _db
        .collection(FirestoreCollections.subscriptionPlans)
        .doc(planId)
        .get();
    if (doc.exists) {
      return SubscriptionPlanModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  // Update subscription plan
  Future<void> updateSubscriptionPlan(
      String planId, Map<String, dynamic> data) async {
    await _db
        .collection(FirestoreCollections.subscriptionPlans)
        .doc(planId)
        .update(data);
  }

  // Delete subscription plan
  Future<void> deleteSubscriptionPlan(String planId) async {
    await _db
        .collection(FirestoreCollections.subscriptionPlans)
        .doc(planId)
        .delete();
  }

  // ============ Subscription Operations ============

  // Create subscription
  Future<String> createSubscription(SubscriptionModel subscription) async {
    final docRef = await _db
        .collection(FirestoreCollections.subscriptions)
        .add(subscription.toMap());
    return docRef.id;
  }

  // Get subscription by ID
  Future<SubscriptionModel?> getSubscription(String subscriptionId) async {
    final doc = await _db
        .collection(FirestoreCollections.subscriptions)
        .doc(subscriptionId)
        .get();
    if (doc.exists) {
      return SubscriptionModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  // Get subscription by QR token
  Future<SubscriptionModel?> getSubscriptionByQRToken(String qrToken) async {
    final querySnapshot = await _db
        .collection(FirestoreCollections.subscriptions)
        .where('qrToken', isEqualTo: qrToken)
        .limit(1)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      return SubscriptionModel.fromMap(
          querySnapshot.docs.first.data(), querySnapshot.docs.first.id);
    }
    return null;
  }

  // Get subscriptions by user ID
  Stream<List<SubscriptionModel>> getSubscriptionsByUser(String userId) {
    return _db
        .collection(FirestoreCollections.subscriptions)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SubscriptionModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Get subscriptions by gym ID
  Stream<List<SubscriptionModel>> getSubscriptionsByGym(String gymId) {
    return _db
        .collection(FirestoreCollections.subscriptions)
        .where('gymId', isEqualTo: gymId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SubscriptionModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Update subscription
  Future<void> updateSubscription(
      String subscriptionId, Map<String, dynamic> data) async {
    await _db
        .collection(FirestoreCollections.subscriptions)
        .doc(subscriptionId)
        .update(data);
  }

  // ============ Payment Operations ============

  // Create payment
  Future<String> createPayment(PaymentModel payment) async {
    final docRef = await _db
        .collection(FirestoreCollections.payments)
        .add(payment.toMap());
    return docRef.id;
  }

  // Get payment by ID
  Future<PaymentModel?> getPayment(String paymentId) async {
    final doc = await _db
        .collection(FirestoreCollections.payments)
        .doc(paymentId)
        .get();
    if (doc.exists) {
      return PaymentModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  // Get payments by user ID
  Stream<List<PaymentModel>> getPaymentsByUser(String userId) {
    return _db
        .collection(FirestoreCollections.payments)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PaymentModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Update payment
  Future<void> updatePayment(
      String paymentId, Map<String, dynamic> data) async {
    await _db
        .collection(FirestoreCollections.payments)
        .doc(paymentId)
        .update(data);
  }

  // ============ Attendance Operations ============

  // Log attendance
  Future<void> logAttendance({
    required String subscriptionId,
    required String userId,
    required String gymId,
    required String scannedBy,
    required String status,
  }) async {
    await _db.collection(FirestoreCollections.attendance).add({
      'subscriptionId': subscriptionId,
      'userId': userId,
      'gymId': gymId,
      'scanTime': FieldValue.serverTimestamp(),
      'status': status,
      'scannedBy': scannedBy,
    });
  }

  // Get attendance by subscription ID
  Future<List<Map<String, dynamic>>> getAttendanceBySubscription(
      String subscriptionId) async {
    final querySnapshot = await _db
        .collection(FirestoreCollections.attendance)
        .where('subscriptionId', isEqualTo: subscriptionId)
        .orderBy('scanTime', descending: true)
        .get();

    return querySnapshot.docs.map((doc) => doc.data()).toList();
  }
}

