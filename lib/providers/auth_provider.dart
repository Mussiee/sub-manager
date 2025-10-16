import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gym_subscription_app/services/firebase_auth_service.dart';
import 'package:gym_subscription_app/services/firestore_service.dart';
import 'package:gym_subscription_app/models/user_model.dart';
import 'package:gym_subscription_app/utils/constants.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuthService _authService = FirebaseAuthService();
  final FirestoreService _firestoreService = FirestoreService();

  User? _currentUser;
  UserModel? _userModel;
  String? _userType;
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  UserModel? get userModel => _userModel;
  String? get userType => _userType;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;

  AuthProvider() {
    _initAuth();
  }

  // Initialize auth state
  Future<void> _initAuth() async {
    _currentUser = _authService.currentUser;
    if (_currentUser != null) {
      await _loadUserData();
    }
    notifyListeners();
  }

  // Load user data from Firestore
  Future<void> _loadUserData() async {
    if (_currentUser != null) {
      _userModel = await _firestoreService.getUser(_currentUser!.uid);
      _userType = _userModel?.userType;
      
      // Save user type to SharedPreferences
      if (_userType != null) {
        await _saveUserType(_userType!);
      }
      notifyListeners();
    }
  }

  // Get user type from SharedPreferences
  Future<String?> getUserType() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(PrefsKeys.userType);
  }

  // Save user type to SharedPreferences
  Future<void> _saveUserType(String userType) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(PrefsKeys.userType, userType);
  }

  // Sign in
  Future<void> signIn(String email, String password, String userType) async {
    try {
      _isLoading = true;
      notifyListeners();

      final credential = await _authService.signInWithEmailAndPassword(
        email,
        password,
      );

      _currentUser = credential.user;
      await _loadUserData();

      // Verify user type matches
      if (_userModel?.userType != userType) {
        await _authService.signOut();
        throw Exception('Invalid user type. Please select the correct login option.');
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Register
  Future<void> register(
    String email,
    String password,
    String name,
    String phone,
    String userType,
  ) async {
    try {
      _isLoading = true;
      notifyListeners();

      final credential = await _authService.registerWithEmailAndPassword(
        email,
        password,
        name,
        phone,
        userType,
      );

      _currentUser = credential.user;
      await _loadUserData();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _authService.signOut();
      _currentUser = null;
      _userModel = null;
      _userType = null;

      // Clear SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(PrefsKeys.userType);

      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _authService.sendPasswordResetEmail(email);
    } catch (e) {
      rethrow;
    }
  }

  // Update profile
  Future<void> updateProfile({
    String? name,
    String? phone,
    String? photoUrl,
  }) async {
    try {
      if (_currentUser == null || _userModel == null) return;

      final updateData = <String, dynamic>{};
      if (name != null) updateData['name'] = name;
      if (phone != null) updateData['phone'] = phone;
      if (photoUrl != null) updateData['photoUrl'] = photoUrl;

      await _firestoreService.updateUser(_currentUser!.uid, updateData);
      
      // Update local user model
      _userModel = _userModel!.copyWith(
        name: name ?? _userModel!.name,
        phone: phone ?? _userModel!.phone,
        photoUrl: photoUrl ?? _userModel!.photoUrl,
      );

      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // Delete account
  Future<void> deleteAccount() async {
    try {
      await _authService.deleteAccount();
      _currentUser = null;
      _userModel = null;
      _userType = null;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // Refresh user data
  Future<void> refreshUser() async {
    await _loadUserData();
  }
}

