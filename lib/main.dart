import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:gym_subscription_app/firebase_options.dart';
import 'package:gym_subscription_app/providers/auth_provider.dart';
import 'package:gym_subscription_app/providers/gym_provider.dart';
import 'package:gym_subscription_app/providers/subscription_provider.dart';
import 'package:gym_subscription_app/providers/user_provider.dart';
import 'package:gym_subscription_app/screens/auth/login_screen.dart';
import 'package:gym_subscription_app/screens/admin/admin_home_screen.dart';
import 'package:gym_subscription_app/screens/user/user_home_screen.dart';
import 'package:gym_subscription_app/widgets/loading_widget.dart';
import 'package:gym_subscription_app/utils/constants.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<void> _initializeFirebase() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => GymProvider()),
        ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: MaterialApp(
        title: 'Gym Subscription App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: AppColors.primaryColor,
          scaffoldBackgroundColor: AppColors.backgroundColor,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primaryColor,
            primary: AppColors.primaryColor,
            secondary: AppColors.secondaryColor,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.primaryColor,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          useMaterial3: true,
        ),
        home: FutureBuilder(
          future: _initializeFirebase(),
          builder: (context, snapshot) {
            // Show loading while initializing
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const LoadingWidget();
            }

            // Show error if initialization failed
            if (snapshot.hasError) {
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: AppColors.errorColor,
                        size: 60,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Firebase Initialization Error',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          'Error: ${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          'Please configure your Firebase project:\n'
                          '1. Create a Firebase project\n'
                          '2. Run: flutter pub run firebase_core:flutterfire_cli configure\n'
                          '3. Replace firebase_options.dart with your config',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            // Firebase initialized, check auth state
            return const AuthWrapper();
          },
        ),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    // Show loading while checking auth state
    if (authProvider.isLoading) {
      return const LoadingWidget();
    }

    // Check if user is authenticated
    if (!authProvider.isAuthenticated) {
      return const LoginScreen();
    }

    // Route based on user type
    final userType = authProvider.userType;
    
    if (userType == UserType.admin) {
      return const AdminHomeScreen();
    } else {
      return const UserHomeScreen();
    }
  }
}
