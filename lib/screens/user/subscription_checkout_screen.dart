import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gym_subscription_app/providers/auth_provider.dart';
import 'package:gym_subscription_app/providers/subscription_provider.dart';
import 'package:gym_subscription_app/models/gym_model.dart';
import 'package:gym_subscription_app/models/subscription_plan_model.dart';
import 'package:gym_subscription_app/screens/user/qr_display_screen.dart';
import 'package:gym_subscription_app/widgets/custom_button.dart';
import 'package:gym_subscription_app/widgets/loading_widget.dart';
import 'package:gym_subscription_app/utils/constants.dart';

class SubscriptionCheckoutScreen extends StatefulWidget {
  final GymModel gym;
  final SubscriptionPlanModel plan;

  const SubscriptionCheckoutScreen({
    super.key,
    required this.gym,
    required this.plan,
  });

  @override
  State<SubscriptionCheckoutScreen> createState() => _SubscriptionCheckoutScreenState();
}

class _SubscriptionCheckoutScreenState extends State<SubscriptionCheckoutScreen> {
  String _selectedPaymentMethod = 'cash';
  bool _isLoading = false;

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'OK',
              style: TextStyle(color: AppColors.primaryColor),
            ),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(String subscriptionId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Success!'),
        content: const Text(
          'Your subscription has been created successfully. You can now view your QR code.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Navigate to QR display
              Navigator.pop(context); // Close dialog
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => QRDisplayScreen(
                    subscriptionId: subscriptionId,
                  ),
                ),
              );
            },
            child: const Text(
              'VIEW QR CODE',
              style: TextStyle(color: AppColors.primaryColor, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _processSubscription() async {
    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();
      final subscriptionProvider = context.read<SubscriptionProvider>();

      if (authProvider.currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Create subscription
      final subscriptionId = await subscriptionProvider.createSubscription(
        userId: authProvider.currentUser!.uid,
        gymId: widget.gym.gymId,
        planId: widget.plan.planId,
        durationDays: widget.plan.durationDays,
        amount: widget.plan.price,
        paymentMethod: _selectedPaymentMethod,
      );

      // For now, we'll automatically complete the payment since it's cash
      // In Phase 5, we'll add proper payment integration
      final subscription = await subscriptionProvider.getSubscription(subscriptionId);
      if (subscription != null && subscription.paymentId != null) {
        await subscriptionProvider.completePayment(
          subscription.paymentId!,
          subscriptionId,
          transactionId: 'CASH-${DateTime.now().millisecondsSinceEpoch}',
        );
      }

      setState(() => _isLoading = false);
      _showSuccessDialog(subscriptionId);
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorDialog('Error', 'Failed to process subscription: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final endDate = DateTime.now().add(Duration(days: widget.plan.durationDays));

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: AppColors.primaryColor,
      ),
      body: LoadingOverlay(
        isLoading: _isLoading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Gym info card
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.grey[200],
                          image: widget.gym.logoUrl != null
                              ? DecorationImage(
                                  image: NetworkImage(widget.gym.logoUrl!),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: widget.gym.logoUrl == null
                            ? const Icon(
                                Icons.fitness_center,
                                size: 30,
                                color: AppColors.primaryColor,
                              )
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.gym.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.gym.address,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Plan details card
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Subscription Plan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow('Plan', widget.plan.name),
                      const Divider(height: 24),
                      _buildDetailRow('Duration', '${widget.plan.durationDays} days'),
                      const Divider(height: 24),
                      _buildDetailRow(
                        'Valid Until',
                        '${endDate.day}/${endDate.month}/${endDate.year}',
                      ),
                      if (widget.plan.description != null && widget.plan.description!.isNotEmpty) ...[
                        const Divider(height: 24),
                        Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.plan.description!,
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Payment method card
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Payment Method',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      RadioListTile<String>(
                        title: const Text('Cash Payment'),
                        subtitle: const Text('Pay at the gym'),
                        value: 'cash',
                        groupValue: _selectedPaymentMethod,
                        activeColor: AppColors.primaryColor,
                        onChanged: (value) {
                          setState(() {
                            _selectedPaymentMethod = value!;
                          });
                        },
                      ),
                      RadioListTile<String>(
                        title: const Text('ArifPay (Coming Soon)'),
                        subtitle: const Text('Pay with QR code'),
                        value: 'arifpay',
                        groupValue: _selectedPaymentMethod,
                        activeColor: AppColors.primaryColor,
                        onChanged: null, // Disabled for now
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Price summary
              Card(
                elevation: 3,
                color: AppColors.primaryColor.withOpacity(0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Amount',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'ETB ${widget.plan.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Confirm button
              CustomButton(
                text: 'CONFIRM SUBSCRIPTION',
                onPressed: _processSubscription,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 8),

              // Terms text
              const Text(
                'By confirming, you agree to the gym\'s terms and conditions',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

