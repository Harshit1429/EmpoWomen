import 'dart:async';
import 'package:get/get.dart';
import 'package:empower/core/constants/app_constants.dart';
import 'package:empower/data/models/sos_alert_model.dart';
import 'package:empower/data/models/trusted_contact_model.dart';
import 'package:empower/data/services/sos_service.dart';
import 'package:empower/data/services/shake_detection_service.dart';
import 'package:empower/data/services/voice_activation_service.dart';
import 'package:empower/data/services/location_service.dart';
import 'package:empower/data/services/emergency_dial_service.dart';
import 'package:empower/data/services/evidence_recording_service.dart';
import 'package:empower/data/services/notification_service.dart';
import 'package:empower/data/repositories/contacts_repository.dart';
import 'package:empower/presentation/controllers/auth_controller.dart';

class SosController extends GetxController {
  late final SosService _sosService;
  final ShakeDetectionService _shakeService = ShakeDetectionService();
  final VoiceActivationService _voiceService = VoiceActivationService();
  final ContactsRepository _contactsRepository = ContactsRepository();
  final EmergencyDialService dialService = EmergencyDialService();

  final RxBool isSosActive = false.obs;
  final RxBool isCountingDown = false.obs;
  final RxInt countdownValue = AppConstants.sosCountdownSeconds.obs;
  final Rx<SosAlertModel?> activeAlert = Rx<SosAlertModel?>(null);
  final RxBool shakeDetectionEnabled = true.obs;
  final RxBool voiceActivationEnabled = false.obs;

  Timer? _countdownTimer;

  @override
  void onInit() {
    super.onInit();
    _sosService = SosService(
      locationService: LocationService(),
      dialService: dialService,
      evidenceService: EvidenceRecordingService(),
      notificationService: NotificationService(),
    );
    _shakeService.onShakeDetected = _handleShakeDetected;
  }

  void enableShakeDetection() {
    shakeDetectionEnabled.value = true;
    _shakeService.start();
  }

  void disableShakeDetection() {
    shakeDetectionEnabled.value = false;
    _shakeService.stop();
  }

  void updateShakeSensitivity(double threshold) {
    _shakeService.updateThreshold(threshold);
  }

  Future<void> enableVoiceActivation() async {
    voiceActivationEnabled.value = true;
    await _voiceService.startListening(onTriggerPhraseHeard: _handleVoiceTrigger);
  }

  Future<void> disableVoiceActivation() async {
    voiceActivationEnabled.value = false;
    await _voiceService.stopListening();
  }

  void _handleShakeDetected() {
    if (isSosActive.value || isCountingDown.value) return;
    startCountdown(SosTriggerType.shake);
  }

  void _handleVoiceTrigger() {
    if (isSosActive.value || isCountingDown.value) return;
    startCountdown(SosTriggerType.voice);
  }

  void startCountdown(SosTriggerType triggerType) {
    isCountingDown.value = true;
    countdownValue.value = AppConstants.sosCountdownSeconds;
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      countdownValue.value--;
      if (countdownValue.value <= 0) {
        timer.cancel();
        isCountingDown.value = false;
        triggerSosNow(triggerType);
      }
    });
  }

  void cancelCountdown() {
    _countdownTimer?.cancel();
    isCountingDown.value = false;
  }

  Future<void> triggerSosNow(SosTriggerType triggerType) async {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser.value;
    if (user == null) return;

    final contacts = await _contactsRepository.getContacts(user.uid);
    final alert = await _sosService.triggerSos(
      userId: user.uid,
      userName: user.name,
      contacts: contacts,
      triggerType: triggerType,
      recordAudio: user.autoRecordEnabled,
      recordVideo: user.autoRecordEnabled,
    );
    activeAlert.value = alert;
    isSosActive.value = true;
  }

  Future<void> callPoliceNow() => dialService.callNumber(AppConstants.policeNumber);

  Future<void> callEmergencyService(String number) => dialService.callNumber(number);

  Future<void> shareLocationOnly(List<TrustedContactModel> contacts) async {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser.value;
    if (user == null) return;
    await triggerSosNow(SosTriggerType.manual);
  }

  Future<void> resolveSos({required bool wasFalseAlarm}) async {
    await _sosService.resolveSos(wasFalseAlarm: wasFalseAlarm);
    isSosActive.value = false;
    activeAlert.value = null;
  }

  @override
  void onClose() {
    _shakeService.stop();
    _voiceService.stopListening();
    _sosService.dispose();
    _countdownTimer?.cancel();
    super.onClose();
  }
}
