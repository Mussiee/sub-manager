import 'package:flutter/material.dart';
import 'package:gym_subscription_app/models/gym_model.dart';
import 'package:gym_subscription_app/models/subscription_plan_model.dart';
import 'package:gym_subscription_app/services/firestore_service.dart';

class GymProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<GymModel> _gyms = [];
  List<SubscriptionPlanModel> _plans = [];
  GymModel? _selectedGym;
  bool _isLoading = false;

  List<GymModel> get gyms => _gyms;
  List<SubscriptionPlanModel> get plans => _plans;
  GymModel? get selectedGym => _selectedGym;
  bool get isLoading => _isLoading;

  // Set selected gym
  void setSelectedGym(GymModel? gym) {
    _selectedGym = gym;
    notifyListeners();
  }

  // Create gym
  Future<String> createGym(GymModel gym) async {
    try {
      _isLoading = true;
      notifyListeners();

      final gymId = await _firestoreService.createGym(gym);

      _isLoading = false;
      notifyListeners();

      return gymId;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Get gym by ID
  Future<GymModel?> getGym(String gymId) async {
    try {
      return await _firestoreService.getGym(gymId);
    } catch (e) {
      rethrow;
    }
  }

  // Load gyms by owner
  void loadGymsByOwner(String ownerId) {
    _firestoreService.getGymsByOwner(ownerId).listen((gyms) {
      _gyms = gyms;
      notifyListeners();
    });
  }

  // Load all active gyms
  void loadAllActiveGyms() {
    _firestoreService.getAllActiveGyms().listen((gyms) {
      _gyms = gyms;
      notifyListeners();
    });
  }

  // Update gym
  Future<void> updateGym(String gymId, Map<String, dynamic> data) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestoreService.updateGym(gymId, data);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Delete gym
  Future<void> deleteGym(String gymId) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestoreService.deleteGym(gymId);
      _gyms.removeWhere((gym) => gym.gymId == gymId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // ============ Subscription Plans ============

  // Create subscription plan
  Future<String> createSubscriptionPlan(SubscriptionPlanModel plan) async {
    try {
      _isLoading = true;
      notifyListeners();

      final planId = await _firestoreService.createSubscriptionPlan(plan);

      _isLoading = false;
      notifyListeners();

      return planId;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Load plans by gym
  void loadPlansByGym(String gymId) {
    _firestoreService.getPlansByGym(gymId).listen((plans) {
      _plans = plans;
      notifyListeners();
    });
  }

  // Get plan by ID
  Future<SubscriptionPlanModel?> getPlan(String planId) async {
    try {
      return await _firestoreService.getPlan(planId);
    } catch (e) {
      rethrow;
    }
  }

  // Update subscription plan
  Future<void> updateSubscriptionPlan(
      String planId, Map<String, dynamic> data) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestoreService.updateSubscriptionPlan(planId, data);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Delete subscription plan
  Future<void> deleteSubscriptionPlan(String planId) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestoreService.deleteSubscriptionPlan(planId);
      _plans.removeWhere((plan) => plan.planId == planId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Search gyms by name
  List<GymModel> searchGyms(String query) {
    if (query.isEmpty) return _gyms;
    
    return _gyms
        .where((gym) =>
            gym.name.toLowerCase().contains(query.toLowerCase()) ||
            gym.address.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}

