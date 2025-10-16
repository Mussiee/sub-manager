import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gym_subscription_app/providers/subscription_provider.dart';
import 'package:gym_subscription_app/providers/user_provider.dart';
import 'package:gym_subscription_app/models/gym_model.dart';
import 'package:gym_subscription_app/models/subscription_model.dart';
import 'package:gym_subscription_app/models/user_model.dart';
import 'package:gym_subscription_app/utils/constants.dart';

class UserManagementScreen extends StatefulWidget {
  final GymModel gym;

  const UserManagementScreen({super.key, required this.gym});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  String _filterStatus = 'all';

  @override
  void initState() {
    super.initState();
    // Load subscriptions for this gym
    context.read<SubscriptionProvider>().loadSubscriptionsByGym(widget.gym.gymId);
  }

  @override
  Widget build(BuildContext context) {
    final subscriptionProvider = context.watch<SubscriptionProvider>();
    
    // Filter subscriptions based on status
    final filteredSubscriptions = _filterStatus == 'all'
        ? subscriptionProvider.subscriptions
        : _filterStatus == 'active'
            ? subscriptionProvider.subscriptions
                .where((sub) => sub.status == SubscriptionStatus.active && sub.isActive)
                .toList()
            : subscriptionProvider.subscriptions
                .where((sub) => sub.status == SubscriptionStatus.expired || sub.isExpired)
                .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
        backgroundColor: AppColors.primaryColor,
      ),
      body: Column(
        children: [
          // Gym header
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.primaryColor.withOpacity(0.1),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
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
                          size: 25,
                          color: AppColors.primaryColor,
                        )
                      : null,
                ),
                const SizedBox(width: 12),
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
                      Text(
                        '${filteredSubscriptions.length} subscribers',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Filter chips
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _buildFilterChip('All', 'all'),
                const SizedBox(width: 8),
                _buildFilterChip('Active', 'active'),
                const SizedBox(width: 8),
                _buildFilterChip('Expired', 'expired'),
              ],
            ),
          ),

          // Subscribers list
          Expanded(
            child: filteredSubscriptions.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No subscribers found',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredSubscriptions.length,
                    itemBuilder: (context, index) {
                      final subscription = filteredSubscriptions[index];
                      return SubscriberCard(subscription: subscription);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filterStatus == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _filterStatus = value;
        });
      },
      selectedColor: AppColors.primaryColor.withOpacity(0.2),
      checkmarkColor: AppColors.primaryColor,
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primaryColor : AppColors.textSecondary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
}

class SubscriberCard extends StatefulWidget {
  final SubscriptionModel subscription;

  const SubscriberCard({super.key, required this.subscription});

  @override
  State<SubscriberCard> createState() => _SubscriberCardState();
}

class _SubscriberCardState extends State<SubscriberCard> {
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final userProvider = context.read<UserProvider>();
    final user = await userProvider.getUser(widget.subscription.userId);
    if (mounted) {
      setState(() {
        _user = user;
      });
    }
  }

  Color _getStatusColor() {
    if (widget.subscription.isExpired) return Colors.red;
    if (widget.subscription.daysRemaining <= 3) return Colors.orange;
    return Colors.green;
  }

  void _showSubscriptionDetails() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                const Center(
                  child: Text(
                    'Subscription Details',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // User info
                if (_user != null) ...[
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundImage: _user!.photoUrl != null
                            ? NetworkImage(_user!.photoUrl!)
                            : null,
                        child: _user!.photoUrl == null
                            ? const Icon(Icons.person, size: 30)
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _user!.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              _user!.phone,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                            Text(
                              _user!.email,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                ],

                // Subscription info
                _buildDetailRow('Status', widget.subscription.status.toUpperCase()),
                const SizedBox(height: 12),
                _buildDetailRow('Start Date', _formatDate(widget.subscription.startDate)),
                const SizedBox(height: 12),
                _buildDetailRow('End Date', _formatDate(widget.subscription.endDate)),
                const SizedBox(height: 12),
                _buildDetailRow(
                  'Days Remaining',
                  widget.subscription.isActive
                      ? '${widget.subscription.daysRemaining} days'
                      : 'Expired',
                ),
                const Divider(height: 32),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: widget.subscription.status == SubscriptionStatus.active
                            ? () async {
                                final subscriptionProvider = context.read<SubscriptionProvider>();
                                await subscriptionProvider.cancelSubscription(
                                  widget.subscription.subscriptionId,
                                );
                                if (context.mounted) {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Subscription suspended')),
                                  );
                                }
                              }
                            : null,
                        icon: const Icon(Icons.block, size: 18),
                        label: const Text('Suspend'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.errorColor,
                          side: const BorderSide(color: AppColors.errorColor),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final subscriptionProvider = context.read<SubscriptionProvider>();
                          final attendance = await subscriptionProvider
                              .getAttendanceHistory(widget.subscription.subscriptionId);
                          
                          if (context.mounted) {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Attendance History'),
                                content: SizedBox(
                                  width: double.maxFinite,
                                  child: attendance.isEmpty
                                      ? const Text('No attendance records')
                                      : ListView.builder(
                                          shrinkWrap: true,
                                          itemCount: attendance.length,
                                          itemBuilder: (context, index) {
                                            final record = attendance[index];
                                            return ListTile(
                                              leading: const Icon(Icons.check_circle, color: Colors.green),
                                              title: Text(record['scanTime']?.toString() ?? 'N/A'),
                                              subtitle: Text(record['status'] ?? 'N/A'),
                                            );
                                          },
                                        ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('CLOSE'),
                                  ),
                                ],
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.history, size: 18),
                        label: const Text('History'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          radius: 25,
          backgroundImage: _user?.photoUrl != null
              ? NetworkImage(_user!.photoUrl!)
              : null,
          child: _user?.photoUrl == null
              ? const Icon(Icons.person)
              : null,
        ),
        title: Text(
          _user?.name ?? 'Loading...',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              _user?.phone ?? '',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 12,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text(
                  'Expires: ${_formatDate(widget.subscription.endDate)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getStatusColor().withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _getStatusColor()),
          ),
          child: Text(
            widget.subscription.isActive ? 'Active' : 'Expired',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: _getStatusColor(),
            ),
          ),
        ),
        onTap: _showSubscriptionDetails,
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
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

