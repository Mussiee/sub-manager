import 'package:flutter/material.dart';
import 'package:gym_subscription_app/models/user_model.dart';
import 'package:gym_subscription_app/services/firestore_service.dart';

class UserProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<UserModel> _users = [];
  UserModel? _selectedUser;
  bool _isLoading = false;

  List<UserModel> get users => _users;
  UserModel? get selectedUser => _selectedUser;
  bool get isLoading => _isLoading;

  // Set selected user
  void setSelectedUser(UserModel? user) {
    _selectedUser = user;
    notifyListeners();
  }

  // Get user by ID
  Future<UserModel?> getUser(String uid) async {
    try {
      _isLoading = true;
      notifyListeners();

      final user = await _firestoreService.getUser(uid);

      _isLoading = false;
      notifyListeners();

      return user;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Update user
  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestoreService.updateUser(uid, data);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }
}

