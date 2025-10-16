import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:gym_subscription_app/providers/auth_provider.dart';
import 'package:gym_subscription_app/providers/gym_provider.dart';
import 'package:gym_subscription_app/models/gym_model.dart';
import 'package:gym_subscription_app/services/storage_service.dart';
import 'package:gym_subscription_app/widgets/custom_button.dart';
import 'package:gym_subscription_app/widgets/custom_text_field.dart';
import 'package:gym_subscription_app/widgets/loading_widget.dart';
import 'package:gym_subscription_app/utils/constants.dart';
import 'package:gym_subscription_app/utils/validators.dart';

class GymSetupScreen extends StatefulWidget {
  final GymModel? gym;

  const GymSetupScreen({super.key, this.gym});

  @override
  State<GymSetupScreen> createState() => _GymSetupScreenState();
}

class _GymSetupScreenState extends State<GymSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _openingTimeController = TextEditingController();
  final _closingTimeController = TextEditingController();
  
  final StorageService _storageService = StorageService();
  final ImagePicker _imagePicker = ImagePicker();
  
  File? _imageFile;
  String? _existingLogoUrl;
  bool _isLoading = false;
  bool _isActive = true;

  bool get _isEditing => widget.gym != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _nameController.text = widget.gym!.name;
      _descriptionController.text = widget.gym!.description ?? '';
      _addressController.text = widget.gym!.address;
      _openingTimeController.text = widget.gym!.openingTime ?? '';
      _closingTimeController.text = widget.gym!.closingTime ?? '';
      _existingLogoUrl = widget.gym!.logoUrl;
      _isActive = widget.gym!.isActive;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _openingTimeController.dispose();
    _closingTimeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      _showErrorDialog('Image Error', 'Failed to pick image: $e');
    }
  }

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

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Success'),
        content: Text(_isEditing
            ? 'Gym updated successfully!'
            : 'Gym created successfully!'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back to admin home
            },
            child: const Text(
              'OK',
              style: TextStyle(color: AppColors.primaryColor),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveGym() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();
      final gymProvider = context.read<GymProvider>();
      
      String? logoUrl = _existingLogoUrl;

      // Upload image if new image selected
      if (_imageFile != null) {
        final tempGymId = _isEditing ? widget.gym!.gymId : DateTime.now().millisecondsSinceEpoch.toString();
        logoUrl = await _storageService.uploadGymLogo(tempGymId, _imageFile!);
      }

      if (_isEditing) {
        // Update existing gym
        await gymProvider.updateGym(widget.gym!.gymId, {
          'name': _nameController.text.trim(),
          'description': _descriptionController.text.trim(),
          'address': _addressController.text.trim(),
          'openingTime': _openingTimeController.text.trim(),
          'closingTime': _closingTimeController.text.trim(),
          'logoUrl': logoUrl,
          'isActive': _isActive,
        });
      } else {
        // Create new gym
        final gym = GymModel(
          gymId: '',
          ownerId: authProvider.currentUser!.uid,
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          logoUrl: logoUrl,
          location: null, // Can be added later with location picker
          address: _addressController.text.trim(),
          openingTime: _openingTimeController.text.trim(),
          closingTime: _closingTimeController.text.trim(),
          category: 'gym',
          isActive: _isActive,
          createdAt: DateTime.now(),
        );

        final gymId = await gymProvider.createGym(gym);
        
        // If image was uploaded with temp ID, re-upload with actual gym ID
        if (_imageFile != null && logoUrl != null) {
          final actualLogoUrl = await _storageService.uploadGymLogo(gymId, _imageFile!);
          await gymProvider.updateGym(gymId, {'logoUrl': actualLogoUrl});
        }
      }

      setState(() => _isLoading = false);
      _showSuccessDialog();
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorDialog('Error', 'Failed to save gym: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Gym' : 'Create Gym'),
        backgroundColor: AppColors.primaryColor,
      ),
      body: LoadingOverlay(
        isLoading: _isLoading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Logo upload section
                Center(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.primaryColor,
                              width: 2,
                            ),
                          ),
                          child: _imageFile != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: Image.file(
                                    _imageFile!,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : _existingLogoUrl != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Image.network(
                                        _existingLogoUrl!,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.add_photo_alternate,
                                      size: 50,
                                      color: AppColors.primaryColor,
                                    ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.upload, size: 18),
                        label: const Text('Upload Logo'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Gym name
                SimpleTextField(
                  controller: _nameController,
                  hintText: 'Enter gym name',
                  labelText: 'Gym Name *',
                  prefixIcon: const Icon(Icons.fitness_center),
                  validator: Validators.gymName,
                ),
                const SizedBox(height: 16),

                // Description
                SimpleTextField(
                  controller: _descriptionController,
                  hintText: 'Enter gym description',
                  labelText: 'Description',
                  prefixIcon: const Icon(Icons.description),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),

                // Address
                SimpleTextField(
                  controller: _addressController,
                  hintText: 'Enter gym address',
                  labelText: 'Address *',
                  prefixIcon: const Icon(Icons.location_on),
                  validator: Validators.address,
                ),
                const SizedBox(height: 16),

                // Operating hours
                Row(
                  children: [
                    Expanded(
                      child: SimpleTextField(
                        controller: _openingTimeController,
                        hintText: '09:00 AM',
                        labelText: 'Opening Time',
                        prefixIcon: const Icon(Icons.access_time),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: SimpleTextField(
                        controller: _closingTimeController,
                        hintText: '09:00 PM',
                        labelText: 'Closing Time',
                        prefixIcon: const Icon(Icons.access_time),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Active status toggle
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Gym Status',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            _isActive ? 'Active' : 'Inactive',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: _isActive
                                  ? Colors.green[700]
                                  : Colors.red[700],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Switch(
                            value: _isActive,
                            onChanged: (value) {
                              setState(() {
                                _isActive = value;
                              });
                            },
                            activeColor: AppColors.primaryColor,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Save button
                CustomButton(
                  text: _isEditing ? 'UPDATE GYM' : 'CREATE GYM',
                  onPressed: _saveGym,
                  isLoading: _isLoading,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

