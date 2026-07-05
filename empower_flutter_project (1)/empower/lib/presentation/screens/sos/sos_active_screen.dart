import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:empower/core/theme/app_theme.dart';
import 'package:empower/presentation/controllers/sos_controller.dart';

/// Full-screen "help is on the way" view shown for the duration of an
/// active SOS. Deliberately hard to dismiss accidentally, and puts the
/// live map + resolve action front and center.
class SosActiveScreen extends StatelessWidget {
  const SosActiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SosController>();

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.sosRedDark,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Obx(() {
              final alert = controller.activeAlert.value;
              return Column(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 60),
                  const SizedBox(height: 16),
                  const Text('SOS is ACTIVE', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text(
                    'Your trusted contacts have been notified with your live location.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: alert != null
                          ? GoogleMap(
                              initialCameraPosition: CameraPosition(target: LatLng(alert.latitude, alert.longitude), zoom: 16),
                              markers: {
                                Marker(markerId: const MarkerId('me'), position: LatLng(alert.latitude, alert.longitude)),
                              },
                            )
                          : Container(color: Colors.white24, child: const Center(child: CircularProgressIndicator(color: Colors.white))),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white)),
                          onPressed: controller.callPoliceNow,
                          child: const Text('Call Police'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.sosRedDark),
                          onPressed: () async {
                            await controller.resolveSos(wasFalseAlarm: false);
                            Get.back();
                          },
                          child: const Text("I'm Safe Now"),
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () async {
                      await controller.resolveSos(wasFalseAlarm: true);
                      Get.back();
                    },
                    child: const Text('This was a false alarm', style: TextStyle(color: Colors.white54)),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}
