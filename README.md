# Gym Subscription Management App

A comprehensive Flutter application for managing gym subscriptions with separate interfaces for gym owners (admins) and customers (users).

## Features

### Admin Side (Gym Owner)
- ✅ **Gym Management**: Create and manage gym profiles with logos, descriptions, locations, and operating hours
- ✅ **Subscription Plans**: Create multiple pricing plans (daily, monthly, 3/6/12 months) with custom durations and prices
- ✅ **User Management**: View all subscribers with their subscription status, expiry dates, and payment information
- ✅ **QR Code Scanner**: Scan user QR codes for entry validation with real-time subscription verification
- ✅ **Attendance Logging**: Automatic logging of all gym entries with timestamps
- ✅ **Access Control**: Suspend or cancel user subscriptions
- ✅ **Notifications**: Send announcements to all active subscribers
- ✅ **Attendance History**: View complete check-in history for each subscriber

### User Side (Customer)
- ✅ **Gym Discovery**: Browse and search available gyms by name or location
- ✅ **Gym Details**: View comprehensive gym information including plans, prices, location, and hours
- ✅ **Subscription Checkout**: Choose and purchase subscription plans
- ✅ **QR Code Generation**: Unique encrypted QR code generated for each subscription
- ✅ **My Subscriptions**: View all active and expired subscriptions
- ✅ **Subscription Status**: Real-time status updates with days remaining
- ✅ **Payment History**: Track all payments and transactions
- ✅ **Notifications**: Receive gym announcements and expiry reminders

## Technology Stack

- **Frontend**: Flutter (Dart)
- **Backend**: Firebase
  - Authentication (Email/Password)
  - Cloud Firestore (Database)
  - Cloud Storage (Image uploads)
  - Cloud Messaging (Notifications - ready for integration)
- **State Management**: Provider
- **QR Code**: qr_flutter, qr_code_scanner
- **Image Handling**: image_picker
- **Animations**: Lottie

## Setup Instructions

### 1. Prerequisites
- Flutter SDK (3.0 or higher)
- Firebase account
- Android Studio / Xcode (for mobile development)

### 2. Firebase Configuration

1. Create a new Firebase project at [Firebase Console](https://console.firebase.google.com/)

2. Enable the following services:
   - Authentication (Email/Password)
   - Cloud Firestore
   - Cloud Storage
   - Cloud Messaging (optional, for push notifications)

3. Configure Firebase for your platforms:
   ```bash
   # Install FlutterFire CLI
   dart pub global activate flutterfire_cli
   
   # Configure Firebase
   flutterfire configure
   ```

4. Replace the placeholder Firebase configuration in `lib/firebase_options.dart` with your actual project configuration

### 3. Firestore Security Rules

Add these security rules to your Firestore:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Gyms collection
    match /gyms/{gymId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        request.resource.data.ownerId == request.auth.uid;
    }
    
    // Subscription plans
    match /subscription_plans/{planId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        exists(/databases/$(database)/documents/gyms/$(resource.data.gymId)) &&
        get(/databases/$(database)/documents/gyms/$(resource.data.gymId)).data.ownerId == request.auth.uid;
    }
    
    // Subscriptions
    match /subscriptions/{subscriptionId} {
      allow read: if request.auth != null && 
        (request.auth.uid == resource.data.userId || 
         exists(/databases/$(database)/documents/gyms/$(resource.data.gymId)) &&
         get(/databases/$(database)/documents/gyms/$(resource.data.gymId)).data.ownerId == request.auth.uid);
      allow create: if request.auth != null && request.auth.uid == request.resource.data.userId;
      allow update: if request.auth != null;
    }
    
    // Payments
    match /payments/{paymentId} {
      allow read: if request.auth != null && request.auth.uid == resource.data.userId;
      allow create, update: if request.auth != null;
    }
    
    // Attendance
    match /attendance/{attendanceId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
    }
    
    // Notifications
    match /notifications/{notificationId} {
      allow read: if request.auth != null && 
        (request.auth.uid == resource.data.userId || resource.data.userId == 'all');
      allow create: if request.auth != null;
      allow update: if request.auth != null && request.auth.uid == resource.data.userId;
    }
  }
}
```

### 4. Storage Rules

Add these storage rules:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /users/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    match /gyms/{gymId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
  }
}
```

### 5. Install Dependencies

```bash
cd gym_subscription_app
flutter pub get
```

### 6. Run the App

```bash
# For Android
flutter run

# For iOS
flutter run --device ios

# For a specific device
flutter devices  # List available devices
flutter run -d <device-id>
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── firebase_options.dart     # Firebase configuration
├── models/                   # Data models
├── providers/                # State management (Provider)
├── services/                 # Firebase & business logic services
├── screens/                  # UI screens
│   ├── auth/                # Login, register, forgot password
│   ├── admin/               # Gym owner screens
│   └── user/                # Customer screens
├── widgets/                 # Reusable UI components
└── utils/                   # Constants, validators, helpers
```

## User Flow

### Admin Flow
1. Register as gym owner
2. Create gym profile (name, logo, location, hours)
3. Add subscription plans with prices
4. View and manage subscribers
5. Scan QR codes for entry validation
6. Send notifications to members

### User Flow
1. Register as customer
2. Browse available gyms
3. View gym details and plans
4. Purchase subscription
5. Receive unique QR code
6. Use QR code for gym entry
7. View subscription status

## Payment Integration

Currently supports:
- ✅ Cash payments (manual confirmation)
- 🔄 ArifPay integration (placeholder ready)

To add payment gateway:
1. Update `subscription_checkout_screen.dart`
2. Integrate payment SDK
3. Handle payment callbacks
4. Update subscription status

## Future Enhancements

- [ ] Review and rating system
- [ ] Analytics dashboard for gym owners
- [ ] Multi-language support
- [ ] Referral program
- [ ] In-app chat support
- [ ] Workout tracking integration
- [ ] Trainer booking system
- [ ] Multiple gym categories (salon, coworking, etc.)

## Development

### Adding New Features

1. Create data model in `models/`
2. Add service methods in `services/`
3. Create provider in `providers/`
4. Build UI in `screens/`
5. Add navigation in respective home screens

### Testing

```bash
# Run unit tests
flutter test

# Run integration tests
flutter drive --target=test_driver/app.dart
```

## Troubleshooting

### Firebase Connection Issues
- Verify `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) are in correct locations
- Run `flutterfire configure` again
- Check Firebase console for enabled services

### QR Scanner Not Working
- Ensure camera permissions are granted
- For Android: Add camera permission in `AndroidManifest.xml`
- For iOS: Add camera usage description in `Info.plist`

### Build Errors
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter run
```

## License

This project is open source and available for personal and commercial use.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## Support

For issues and questions, please open an issue in the repository.
