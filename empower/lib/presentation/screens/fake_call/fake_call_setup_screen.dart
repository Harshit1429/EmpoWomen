import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:empower/core/theme/app_theme.dart';
import 'package:empower/data/services/fake_call_service.dart';

class FakeCallSetupScreen extends StatefulWidget {
  const FakeCallSetupScreen({super.key});

  @override
  State<FakeCallSetupScreen> createState() => _FakeCallSetupScreenState();
}

class _FakeCallSetupScreenState extends State<FakeCallSetupScreen> {
  final FakeCallService _fakeCallService = FakeCallService();
  final _nameController = TextEditingController(text: 'Mom');
  final _numberController = TextEditingController(text: '+91 98765 43210');
  int _delaySeconds = 5;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fake Call')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Simulate an incoming call to give yourself a natural reason to leave an uncomfortable situation.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Caller name')),
            const SizedBox(height: 16),
            TextField(controller: _numberController, decoration: const InputDecoration(labelText: 'Caller number')),
            const SizedBox(height: 24),
            const Text('Trigger call after:', style: TextStyle(fontWeight: FontWeight.w600)),
            Wrap(
              spacing: 10,
              children: [0, 5, 15, 30, 60].map((s) {
                return ChoiceChip(
                  label: Text(s == 0 ? 'Now' : '${s}s'),
                  selected: _delaySeconds == s,
                  onSelected: (_) => setState(() => _delaySeconds = s),
                );
              }).toList(),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.call),
                label: Text(_delaySeconds == 0 ? 'Trigger Fake Call Now' : 'Schedule Fake Call'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.safeGreen),
                onPressed: _handleTrigger,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleTrigger() {
    if (_delaySeconds == 0) {
      _fakeCallService.triggerNow(callerName: _nameController.text, callerNumber: _numberController.text);
    } else {
      _fakeCallService.scheduleFakeCall(
        delay: Duration(seconds: _delaySeconds),
        callerName: _nameController.text,
        callerNumber: _numberController.text,
      );
      Get.back();
      Get.snackbar('Fake call scheduled', 'Ringing in $_delaySeconds seconds.');
    }
  }
}
