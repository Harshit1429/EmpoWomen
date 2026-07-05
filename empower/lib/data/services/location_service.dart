import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:empower/core/constants/app_constants.dart';
import 'package:logger/logger.dart';

class LocationService {
  final Logger _logger = Logger();
  StreamSubscription<Position>? _positionSubscription;

  Future<bool> ensurePermissions() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _logger.w('Location services are disabled.');
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return false;
    }

    if (permission == LocationPermission.deniedForever) {
      _logger.w('Location permissions are permanently denied.');
      return false;
    }

    if (permission == LocationPermission.whileInUse) {
      final bg = await Geolocator.requestPermission();
      _logger.i('Background location permission result: $bg');
    }

    return true;
  }

  Future<Position?> getCurrentPosition() async {
    final ok = await ensurePermissions();
    if (!ok) return null;
    return Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  Future<String?> reverseGeocode(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isEmpty) return null;
      final p = placemarks.first;
      return [p.street, p.subLocality, p.locality, p.postalCode]
          .where((e) => e != null && e.isNotEmpty)
          .join(', ');
    } catch (e) {
      _logger.e('Reverse geocode failed: $e');
      return null;
    }
  }

  Stream<Position> streamPosition() {
    final settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: AppConstants.locationDistanceFilterMeters.toInt(),
    );
    return Geolocator.getPositionStream(locationSettings: settings);
  }

  void dispose() {
    _positionSubscription?.cancel();
  }

  String buildGoogleMapsLink(double lat, double lng) =>
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng';

  double distanceBetweenMeters(double lat1, double lon1, double lat2, double lon2) =>
      Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
}
