import 'package:flutter/material.dart';

// App Colors
class AppColors {
  static const Color primaryColor = Color(0xFF6200EA);
  static const Color secondaryColor = Color(0xFF03DAC6);
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color cardColor = Colors.white;
  static const Color errorColor = Color(0xFFB00020);
  static const Color successColor = Color(0xFF4CAF50);
  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF757575);
}

// User Types
class UserType {
  static const String admin = 'admin';
  static const String user = 'user';
}

// Subscription Status
class SubscriptionStatus {
  static const String active = 'active';
  static const String expired = 'expired';
  static const String cancelled = 'cancelled';
  static const String pending = 'pending';
}

// Payment Status
class PaymentStatus {
  static const String pending = 'pending';
  static const String completed = 'completed';
  static const String failed = 'failed';
}

// Attendance Status
class AttendanceStatus {
  static const String valid = 'valid';
  static const String expired = 'expired';
  static const String invalid = 'invalid';
}

// Notification Types
class NotificationType {
  static const String announcement = 'announcement';
  static const String expiryReminder = 'expiry_reminder';
  static const String paymentConfirmation = 'payment_confirmation';
  static const String general = 'general';
}

// Subscription Plan Durations
class PlanDuration {
  static const int daily = 1;
  static const int monthly = 30;
  static const int threeMonths = 90;
  static const int sixMonths = 180;
  static const int yearly = 365;
}

// Firestore Collections
class FirestoreCollections {
  static const String gyms = 'gyms';
  static const String users = 'users';
  static const String subscriptions = 'subscriptions';
  static const String subscriptionPlans = 'subscription_plans';
  static const String payments = 'payments';
  static const String attendance = 'attendance';
  static const String notifications = 'notifications';
}

// Shared Preferences Keys
class PrefsKeys {
  static const String userType = 'userType';
  static const String userId = 'userId';
  static const String isFirstLaunch = 'isFirstLaunch';
}

// Error Messages
class ErrorMessages {
  static const String networkError = 'Check your internet connection';
  static const String userNotFound = 'User not found, please register';
  static const String wrongPassword = 'Incorrect password';
  static const String emailInUse = 'Email already in use';
  static const String invalidEmail = 'Invalid email';
  static const String weakPassword = 'Password is too weak';
  static const String tooManyRequests = 'Too many attempts. Please try again later';
  static const String genericError = 'Something went wrong. Please try again';
}

