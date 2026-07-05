import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:empower/core/theme/app_theme.dart';
import 'package:empower/presentation/controllers/settings_controller.dart';
import 'package:empower/presentation/controllers/sos_controller.dart';
import 'package:empower/presentation/controllers/auth_controller.dart';
import 'package:empower/presentation/screens/auth/login_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Get.find<SettingsController>();
    final sos = Get.find<SosController>();
    final auth = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const _SectionHeader('Detection'),
          Obx(() => SwitchListTile(
                title: const Text('Shake to trigger SOS'),
                subtitle: const Text('Shake your phone hard 3 times to send an alert'),
                value: sos.shakeDetectionEnabled.value,
                onChanged: (v) => v ? sos.enableShakeDetection() : sos.disableShakeDetection(),
              )),
          Obx(() => ListTile(
                title: const Text('Shake sensitivity'),
                subtitle: Slider(
                  value: settings.shakeSensitivity.value,
                  min: 8,
                  max: 25,
                  divisions: 17,
                  label: settings.shakeSensitivity.value.toStringAsFixed(0),
                  onChanged: (v) {
                    settings.setShakeSensitivity(v);
                    sos.updateShakeSensitivity(v);
                  },
                ),
              )),
          Obx(() => SwitchListTile(
                title: const Text('Voice-activated SOS'),
                subtitle: const Text('Say "help me" or "emergency" to trigger an alert'),
                value: sos.voiceActivationEnabled.value,
                onChanged: (v) => v ? sos.enableVoiceActivation() : sos.disableVoiceActivation(),
              )),
          const _SectionHeader('Safety'),
          Obx(() => SwitchListTile(
                title: const Text('Run protection in background'),
                subtitle: const Text('Keep shake/voice detection active when app is minimized'),
                value: settings.backgroundServiceEnabled.value,
                onChanged: settings.toggleBackgroundService,
              )),
          Obx(() => SwitchListTile(
                title: const Text('Offline SMS fallback'),
                subtitle: const Text('Send SOS via SMS if there is no internet connection'),
                value: settings.offlineSmsFallbackEnabled.value,
                onChanged: settings.toggleOfflineSmsFallback,
              )),
          const _SectionHeader('Appearance'),
          Obx(() => SwitchListTile(
                title: const Text('Dark mode'),
                value: settings.isDarkMode.value,
                onChanged: settings.toggleDarkMode,
              )),
          Obx(() => ListTile(
                title: const Text('Language'),
                trailing: DropdownButton<String>(
                  value: settings.languageCode.value,
                  items: const [
                    DropdownMenuItem(value: 'en', child: Text('English')),
                    DropdownMenuItem(value: 'hi', child: Text('हिन्दी')),
                  ],
                  onChanged: (v) => settings.setLanguage(v ?? 'en'),
                ),
              )),
          const _SectionHeader('Account'),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.sosRed),
            title: const Text('Log Out', style: TextStyle(color: AppColors.sosRed)),
            onTap: () async {
              await auth.signOut();
              Get.offAll(() => const LoginScreen());
            },
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
      child: Text(title, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13)),
    );
  }
}
