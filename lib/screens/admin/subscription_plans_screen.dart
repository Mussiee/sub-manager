import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gym_subscription_app/providers/gym_provider.dart';
import 'package:gym_subscription_app/models/gym_model.dart';
import 'package:gym_subscription_app/models/subscription_plan_model.dart';
import 'package:gym_subscription_app/widgets/custom_text_field.dart';
import 'package:gym_subscription_app/utils/constants.dart';
import 'package:gym_subscription_app/utils/validators.dart';

class SubscriptionPlansScreen extends StatefulWidget {
  final GymModel gym;

  const SubscriptionPlansScreen({super.key, required this.gym});

  @override
  State<SubscriptionPlansScreen> createState() => _SubscriptionPlansScreenState();
}

class _SubscriptionPlansScreenState extends State<SubscriptionPlansScreen> {
  @override
  void initState() {
    super.initState();
    final gymProvider = context.read<GymProvider>();
    gymProvider.loadPlansByGym(widget.gym.gymId);
  }

  void _showAddPlanDialog({SubscriptionPlanModel? plan}) {
    showDialog(
      context: context,
      builder: (context) => AddPlanDialog(
        gym: widget.gym,
        plan: plan,
      ),
    );
  }

  void _showDeleteConfirmation(SubscriptionPlanModel plan) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Plan'),
        content: Text('Are you sure you want to delete "${plan.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await context.read<GymProvider>().deleteSubscriptionPlan(plan.planId);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Plan deleted successfully')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
            child: const Text(
              'DELETE',
              style: TextStyle(color: AppColors.errorColor),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gymProvider = context.watch<GymProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Subscription Plans'),
        backgroundColor: AppColors.primaryColor,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Gym info header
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
                        '${gymProvider.plans.length} plans',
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

          // Plans list
          Expanded(
            child: gymProvider.plans.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.price_change,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No subscription plans yet',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add your first plan to get started',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: gymProvider.plans.length,
                    itemBuilder: (context, index) {
                      final plan = gymProvider.plans[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: plan.isActive
                                  ? AppColors.primaryColor.withOpacity(0.1)
                                  : Colors.grey[200],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                '${plan.durationDays}d',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: plan.isActive
                                      ? AppColors.primaryColor
                                      : Colors.grey[600],
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            plan.name,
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
                                'ETB ${plan.price.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryColor,
                                ),
                              ),
                              if (plan.description != null && plan.description!.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  plan.description!,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Active status indicator
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: plan.isActive
                                      ? Colors.green[50]
                                      : Colors.red[50],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  plan.isActive ? 'Active' : 'Inactive',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: plan.isActive
                                        ? Colors.green[700]
                                        : Colors.red[700],
                                  ),
                                ),
                              ),
                              // More options
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    _showAddPlanDialog(plan: plan);
                                  } else if (value == 'toggle') {
                                    context.read<GymProvider>().updateSubscriptionPlan(
                                      plan.planId,
                                      {'isActive': !plan.isActive},
                                    );
                                  } else if (value == 'delete') {
                                    _showDeleteConfirmation(plan);
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'edit',
                                    child: Row(
                                      children: [
                                        Icon(Icons.edit, size: 18),
                                        SizedBox(width: 8),
                                        Text('Edit'),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'toggle',
                                    child: Row(
                                      children: [
                                        Icon(
                                          plan.isActive
                                              ? Icons.toggle_off
                                              : Icons.toggle_on,
                                          size: 18,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(plan.isActive
                                            ? 'Deactivate'
                                            : 'Activate'),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        Icon(Icons.delete, size: 18, color: AppColors.errorColor),
                                        SizedBox(width: 8),
                                        Text('Delete', style: TextStyle(color: AppColors.errorColor)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddPlanDialog(),
        backgroundColor: AppColors.primaryColor,
        icon: const Icon(Icons.add),
        label: const Text('Add Plan'),
      ),
    );
  }
}

// Dialog for adding/editing subscription plan
class AddPlanDialog extends StatefulWidget {
  final GymModel gym;
  final SubscriptionPlanModel? plan;

  const AddPlanDialog({
    super.key,
    required this.gym,
    this.plan,
  });

  @override
  State<AddPlanDialog> createState() => _AddPlanDialogState();
}

class _AddPlanDialogState extends State<AddPlanDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _durationController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  bool _isLoading = false;

  bool get _isEditing => widget.plan != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _nameController.text = widget.plan!.name;
      _priceController.text = widget.plan!.price.toString();
      _durationController.text = widget.plan!.durationDays.toString();
      _descriptionController.text = widget.plan!.description ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _durationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _savePlan() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final gymProvider = context.read<GymProvider>();

      if (_isEditing) {
        await gymProvider.updateSubscriptionPlan(
          widget.plan!.planId,
          {
            'name': _nameController.text.trim(),
            'price': double.parse(_priceController.text.trim()),
            'durationDays': int.parse(_durationController.text.trim()),
            'description': _descriptionController.text.trim(),
          },
        );
      } else {
        final plan = SubscriptionPlanModel(
          planId: '',
          gymId: widget.gym.gymId,
          name: _nameController.text.trim(),
          durationDays: int.parse(_durationController.text.trim()),
          price: double.parse(_priceController.text.trim()),
          description: _descriptionController.text.trim(),
          isActive: true,
          createdAt: DateTime.now(),
        );

        await gymProvider.createSubscriptionPlan(plan);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Plan updated successfully'
                  : 'Plan created successfully',
            ),
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Edit Plan' : 'Add Plan'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SimpleTextField(
                controller: _nameController,
                hintText: 'e.g., Monthly',
                labelText: 'Plan Name',
                validator: (value) => Validators.required(value, 'plan name'),
              ),
              const SizedBox(height: 16),
              SimpleTextField(
                controller: _priceController,
                hintText: 'e.g., 500',
                labelText: 'Price (ETB)',
                keyboardType: TextInputType.number,
                validator: Validators.price,
              ),
              const SizedBox(height: 16),
              SimpleTextField(
                controller: _durationController,
                hintText: 'e.g., 30',
                labelText: 'Duration (Days)',
                keyboardType: TextInputType.number,
                validator: Validators.duration,
              ),
              const SizedBox(height: 16),
              SimpleTextField(
                controller: _descriptionController,
                hintText: 'Optional description',
                labelText: 'Description',
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('CANCEL'),
        ),
        TextButton(
          onPressed: _isLoading ? null : _savePlan,
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(_isEditing ? 'UPDATE' : 'CREATE'),
        ),
      ],
    );
  }
}

