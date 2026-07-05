import 'package:geofence_service/geofence_service.dart';
import 'package:logger/logger.dart';

class GeofenceWrapperService {
  final GeofenceService _geofenceService = GeofenceService.instance.setup(
    interval: 5000,
    accuracy: 100,
    loiteringDelayMs: 60000,
    statusChangeDelayMs: 10000,
    useActivityRecognition: false,
    allowMockLocations: false,
    printDevLog: false,
  );
  final Logger _logger = Logger();
  final List<Geofence> _geofences = [];

  void addSafeZone({required String id, required double lat, required double lng, double radiusMeters = 100}) {
    final geofence = Geofence(
      id: id,
      latitude: lat,
      longitude: lng,
      radius: [GeofenceRadius(id: 'radius_${radiusMeters.toInt()}m', length: radiusMeters)],
    );
    _geofences.add(geofence);
    _geofenceService.addGeofence(geofence);
  }

  void start({required void Function(Geofence geofence, GeofenceRadius radius, GeofenceStatus status) onStatusChanged}) {
    _geofenceService.addGeofenceStatusChangeListener((geofence, radius, status, location) async {
      onStatusChanged(geofence, radius, status);
    });

    _geofenceService.start(_geofences).catchError((e) {
      _logger.e('Geofence service failed to start: $e');
    });
  }

  void stop() {
    _geofenceService.stop();
    _geofences.clear();
  }
}
