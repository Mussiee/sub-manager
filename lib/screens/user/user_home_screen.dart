import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gym_subscription_app/providers/auth_provider.dart';
import 'package:gym_subscription_app/providers/subscription_provider.dart';
import 'package:gym_subscription_app/screens/user/gym_discovery_screen.dart';
import 'package:gym_subscription_app/screens/user/my_subscriptions_screen.dart';
import 'package:gym_subscription_app/utils/constants.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const GymDiscoveryScreen(),
      const MySubscriptionsScreen(),
    ];

    // Load user subscriptions
    final authProvider = context.read<AuthProvider>();
    final subscriptionProvider = context.read<SubscriptionProvider>();
    if (authProvider.currentUser != null) {
      subscriptionProvider.loadSubscriptionsByUser(authProvider.currentUser!.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gym Subscriptions'),
        backgroundColor: AppColors.primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              // Profile screen will be added in Phase 6
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(authProvider.userModel?.name ?? 'User'),
                  content: Text(authProvider.userModel?.email ?? ''),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('CLOSE'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        authProvider.signOut();
                      },
                      child: const Text('LOGOUT', style: TextStyle(color: AppColors.errorColor)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        selectedItemColor: AppColors.primaryColor,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.explore),
            label: 'Discover',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.card_membership),
            label: 'My Subscriptions',
          ),
        ],
      ),
    );
  }
}

