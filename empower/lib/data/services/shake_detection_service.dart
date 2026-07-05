import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:empower/core/constants/app_constants.dart';

class ShakeDetectionService {
  StreamSubscription<AccelerometerEvent>? _subscription;
  final List<DateTime> _shakeTimestamps = [];

  double threshold;
  final int shakesRequired;
  final int windowMillis;
  void Function()? onShakeDetected;

  ShakeDetectionService({
    this.threshold = AppConstants.defaultShakeThreshold,
    this.shakesRequired = AppConstants.shakesRequiredToTrigger,
    this.windowMillis = AppConstants.shakeWindowMillis,
  });

  void start() {
    _subscription ??= accelerometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen(_onAccelerometerEvent);
  }

  void _onAccelerometerEvent(AccelerometerEvent event) {
    final magnitude = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
    final delta = (magnitude - 9.8).abs();

    if (delta > threshold) {
      final now = DateTime.now();
      _shakeTimestamps.add(now);
      _shakeTimestamps.removeWhere((t) => now.difference(t).inMilliseconds > windowMillis);

      if (_shakeTimestamps.length >= shakesRequired) {
        _shakeTimestamps.clear();
        onShakeDetected?.call();
      }
    }
  }

  void updateThreshold(double newThreshold) {
    threshold = newThreshold;
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;
    _shakeTimestamps.clear();
  }
}
