import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:empower/core/theme/app_theme.dart';
import 'package:empower/presentation/controllers/auth_controller.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthController _authController = Get.find<AuthController>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _bloodGroupController;
  late TextEditingController _medicalController;

  @override
  void initState() {
    super.initState();
    final user = _authController.currentUser.value;
    _nameController = TextEditingController(text: user?.name ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _bloodGroupController = TextEditingController(text: user?.bloodGroup ?? '');
    _medicalController = TextEditingController(text: user?.medicalNotes ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile'), actions: [
        IconButton(icon: const Icon(Icons.check), onPressed: _saveProfile),
      ]),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            Center(
              child: CircleAvatar(
                radius: 44,
                backgroundColor: AppColors.primary.withOpacity(0.15),
                child: const Icon(Icons.person, size: 48, color: AppColors.primary),
              ),
            ),
            const SizedBox(height: 24),
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Full Name')),
            const SizedBox(height: 16),
            TextField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Phone')),
            const SizedBox(height: 16),
            TextField(controller: _bloodGroupController, decoration: const InputDecoration(labelText: 'Blood Group (for responders)')),
            const SizedBox(height: 16),
            TextField(
              controller: _medicalController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Medical notes (allergies, conditions)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            const Text(
              'This information is shared with first responders and your trusted contacts only during an active SOS.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  void _saveProfile() {
    final user = _authController.currentUser.value;
    if (user == null) return;
    final updated = user.copyWith(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      bloodGroup: _bloodGroupController.text.trim(),
      medicalNotes: _medicalController.text.trim(),
    );
    _authController.updateProfile(updated);
    Get.back();
  }
}
