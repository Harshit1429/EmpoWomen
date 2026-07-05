import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';
import 'package:get/get.dart';
import 'package:empower/presentation/screens/fake_call/incoming_call_screen.dart';

class FakeCallService {
  final AudioPlayer _player = AudioPlayer();
  Timer? _scheduledTimer;

  Future<void> triggerNow({
    String callerName = 'Mom',
    String callerNumber = '+91 98765 43210',
  }) async {
    Get.to(
      () => IncomingCallScreen(
        callerName: callerName,
        callerNumber: callerNumber,
        onAnswer: _stopRinging,
        onDecline: _stopRinging,
      ),
      transition: Transition.fadeIn,
    );
    await _startRinging();
  }

  void scheduleFakeCall({
    required Duration delay,
    String callerName = 'Mom',
    String callerNumber = '+91 98765 43210',
  }) {
    _scheduledTimer?.cancel();
    _scheduledTimer = Timer(delay, () {
      triggerNow(callerName: callerName, callerNumber: callerNumber);
    });
  }

  void cancelScheduled() {
    _scheduledTimer?.cancel();
    _scheduledTimer = null;
  }

  Future<void> _startRinging() async {
    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.play(AssetSource('audio/ringtone.mp3'));
    } catch (_) {}
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(pattern: [500, 1000, 500, 1000], repeat: 0);
    }
  }

  void _stopRinging() {
    _player.stop();
    Vibration.cancel();
  }

  void dispose() {
    _scheduledTimer?.cancel();
    _player.dispose();
  }
}
