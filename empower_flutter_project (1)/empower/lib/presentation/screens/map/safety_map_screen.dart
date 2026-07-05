import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:empower/core/theme/app_theme.dart';
import 'package:empower/presentation/controllers/incident_controller.dart';
import 'package:empower/data/models/incident_model.dart';

/// Community-sourced safety map: shows nearby incident reports so
/// users can spot unsafe patterns (poorly lit streets, repeated
/// harassment reports) before walking through an area.
class SafetyMapScreen extends StatelessWidget {
  const SafetyMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<IncidentController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Safety Map')),
      body: Obx(() {
        final lat = controller.currentLat.value;
        final lng = controller.currentLng.value;
        if (lat == null || lng == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return GoogleMap(
          initialCameraPosition: CameraPosition(target: LatLng(lat, lng), zoom: 14),
          myLocationEnabled: true,
          markers: controller.nearbyIncidents.map((incident) {
            return Marker(
              markerId: MarkerId(incident.id),
              position: LatLng(incident.latitude, incident.longitude),
              icon: BitmapDescriptor.defaultMarkerWithHue(_hueFor(incident.category)),
              infoWindow: InfoWindow(title: incident.category.name, snippet: incident.description),
            );
          }).toSet(),
        );
      }),
    );
  }

  double _hueFor(IncidentCategory category) {
    switch (category) {
      case IncidentCategory.assault:
      case IncidentCategory.harassment:
        return BitmapDescriptor.hueRed;
      case IncidentCategory.stalking:
      case IncidentCategory.suspiciousActivity:
        return BitmapDescriptor.hueOrange;
      case IncidentCategory.poorLighting:
        return BitmapDescriptor.hueYellow;
      case IncidentCategory.theft:
        return BitmapDescriptor.hueViolet;
      case IncidentCategory.other:
        return BitmapDescriptor.hueAzure;
    }
  }
}
