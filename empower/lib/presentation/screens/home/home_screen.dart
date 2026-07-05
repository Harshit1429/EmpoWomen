import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:empower/core/theme/app_theme.dart';
import 'package:empower/core/constants/app_constants.dart';
import 'package:empower/presentation/controllers/auth_controller.dart';
import 'package:empower/presentation/controllers/sos_controller.dart';
import 'package:empower/data/models/sos_alert_model.dart';
import 'package:empower/presentation/widgets/sos_button.dart';
import 'package:empower/presentation/widgets/quick_action_tile.dart';
import 'package:empower/presentation/screens/sos/sos_active_screen.dart';
import 'package:empower/presentation/screens/contacts/contacts_screen.dart';
import 'package:empower/presentation/screens/fake_call/fake_call_setup_screen.dart';
import 'package:empower/presentation/screens/map/safety_map_screen.dart';
import 'package:empower/presentation/screens/settings/settings_screen.dart';
import 'package:empower/presentation/screens/incidents/report_incident_screen.dart';
import 'package:empower/presentation/screens/profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthController _authController = Get.find<AuthController>();
  final SosController _sosController = Get.find<SosController>();

  @override
  void initState() {
    super.initState();
    // Shake detection runs the moment the user lands on Home, since
    // that is effectively "app is open and ready to protect me."
    _sosController.enableShakeDetection();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text('Hi, ${_authController.currentUser.value?.name.split(' ').first ?? ''} 👋')),
        actions: [
          IconButton(icon: const Icon(Icons.person_outline), onPressed: () => Get.to(() => const ProfileScreen())),
          IconButton(icon: const Icon(Icons.settings_outlined), onPressed: () => Get.to(() => const SettingsScreen())),
        ],
      ),
      body: Obx(() {
        if (_sosController.isSosActive.value) {
          WidgetsBinding.instance.addPostFrameCallback((_) => Get.to(() => const SosActiveScreen()));
        }
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 20),
                if (_sosController.isCountingDown.value) _buildCountdownBanner(),
                const SizedBox(height: 10),
                SosButton(
                  isActive: _sosController.isSosActive.value,
                  onActivated: () => _sosController.startCountdown(SosTriggerType.manual),
                ),
                const SizedBox(height: 14),
                const Text('Hold the button for 1.2s to send an SOS', style: TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 30),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  children: [
                    QuickActionTile(icon: Icons.local_police, label: 'Call Police', color: AppColors.sosRed, onTap: _sosController.callPoliceNow),
                    QuickActionTile(icon: Icons.phone_forwarded, label: 'Fake Call', color: AppColors.safeGreen, onTap: () => Get.to(() => const FakeCallSetupScreen())),
                    QuickActionTile(icon: Icons.people_alt, label: 'Contacts', color: AppColors.primary, onTap: () => Get.to(() => const ContactsScreen())),
                    QuickActionTile(icon: Icons.map, label: 'Safety Map', color: AppColors.warningAmber, onTap: () => Get.to(() => const SafetyMapScreen())),
                    QuickActionTile(icon: Icons.report, label: 'Report Area', color: Colors.brown, onTap: () => Get.to(() => const ReportIncidentScreen())),
                    QuickActionTile(icon: Icons.share_location, label: 'Share Location', color: Colors.teal, onTap: () => _sosController.triggerSosNow(SosTriggerType.manual)),
                  ],
                ),
                const SizedBox(height: 30),
                _buildEmergencyServicesList(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildCountdownBanner() {
    return Obx(() => Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(color: AppColors.sosRed.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              Text('Sending SOS in ${_sosController.countdownValue.value}s', style: const TextStyle(color: AppColors.sosRedDark, fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              TextButton(onPressed: _sosController.cancelCountdown, child: const Text('Cancel')),
            ],
          ),
        ));
  }

  Widget _buildEmergencyServicesList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Emergency Services', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 10),
        ...AppConstants.emergencyServices.entries.map((e) => Card(
              child: ListTile(
                leading: const Icon(Icons.call, color: AppColors.safeGreen),
                title: Text(e.key),
                subtitle: Text(e.value),
                onTap: () => _sosController.callEmergencyService(e.value),
              ),
            )),
      ],
    );
  }
}
