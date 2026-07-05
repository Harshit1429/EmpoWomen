import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';
import 'package:logger/logger.dart';
import 'package:empower/core/constants/app_constants.dart';
import 'package:empower/data/models/sos_alert_model.dart';
import 'package:empower/data/models/trusted_contact_model.dart';
import 'package:empower/data/services/location_service.dart';
import 'package:empower/data/services/emergency_dial_service.dart';
import 'package:empower/data/services/evidence_recording_service.dart';
import 'package:empower/data/services/notification_service.dart';

void unawaited(Future<void> future) {}

class SosService {
  final LocationService _locationService;
  final EmergencyDialService _dialService;
  final EvidenceRecordingService _evidenceService;
  final NotificationService _notificationService;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Logger _logger = Logger();
  final Uuid _uuid = const Uuid();

  StreamSubscription<Position>? _liveTrackingSub;
  String? _activeAlertId;

  SosService({
    required LocationService locationService,
    required EmergencyDialService dialService,
    required EvidenceRecordingService evidenceService,
    required NotificationService notificationService,
  })  : _locationService = locationService,
        _dialService = dialService,
        _evidenceService = evidenceService,
        _notificationService = notificationService;

  bool get isActive => _activeAlertId != null;

  Future<SosAlertModel> triggerSos({
    required String userId,
    required String userName,
    required List<TrustedContactModel> contacts,
    required SosTriggerType triggerType,
    bool recordAudio = true,
    bool recordVideo = true,
  }) async {
    final position = await _locationService.getCurrentPosition();
    final lat = position?.latitude ?? 0.0;
    final lng = position?.longitude ?? 0.0;
    final address = position != null ? await _locationService.reverseGeocode(lat, lng) : null;

    final alertId = _uuid.v4();
    _activeAlertId = alertId;

    final alert = SosAlertModel(
      id: alertId,
      userId: userId,
      userName: userName,
      latitude: lat,
      longitude: lng,
      address: address,
      triggerType: triggerType,
      notifiedContactIds: contacts.map((c) => c.id).toList(),
    );

    if (recordAudio) unawaited(_evidenceService.startAudioRecording());
    if (recordVideo) unawaited(_evidenceService.startVideoRecording());

    try {
      await _firestore.collection(AppConstants.sosAlertsCollection).doc(alertId).set(alert.toMap());
    } catch (e) {
      _logger.e('Failed to write SOS alert to Firestore: $e');
    }

    // Primary delivery is the Firestore write above, which a Cloud
    // Function fans out as a push notification to any contact who has
    // the app installed. As a fallback for contacts who don't, open
    // the native SMS composer pre-filled and addressed to everyone -
    // this needs one tap from the user to actually send (true silent
    // SMS requires being the device's default SMS handler, which a
    // safety app can't realistically be on the Play Store).
    final mapsLink = _locationService.buildGoogleMapsLink(lat, lng);
    final message = _dialService.buildSosMessage(userName: userName, mapsLink: mapsLink, address: address);
    final sorted = [...contacts]..sort((a, b) => a.priority.compareTo(b.priority));
    unawaited(_dialService.broadcastSms(
      numbers: sorted.where((c) => c.notifyOnSos).map((c) => c.phone).toList(),
      message: message,
    ));

    unawaited(_notificationService.showLocalNotification(
      title: 'SOS Activated',
      body: 'Your trusted contacts are being notified with your location.',
    ));

    _startLiveTracking(alertId);
    return alert;
  }

  void _startLiveTracking(String alertId) {
    _liveTrackingSub?.cancel();
    _liveTrackingSub = _locationService.streamPosition().listen((pos) async {
      try {
        await _firestore.collection(AppConstants.sosAlertsCollection).doc(alertId).update({
          'latitude': pos.latitude,
          'longitude': pos.longitude,
          'lastUpdated': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        _logger.e('Live tracking update failed: $e');
      }
    });
  }

  Future<void> resolveSos({required bool wasFalseAlarm}) async {
    if (_activeAlertId == null) return;
    _liveTrackingSub?.cancel();
    _liveTrackingSub = null;

    final audioPath = await _evidenceService.stopAudioRecording();
    final videoPath = await _evidenceService.stopVideoRecording();

    String? audioUrl;
    String? videoUrl;
    final doc = await _firestore.collection(AppConstants.sosAlertsCollection).doc(_activeAlertId).get();
    final userId = doc.data()?['userId'] as String? ?? '';

    if (audioPath != null) {
      audioUrl = await _evidenceService.uploadEvidence(localPath: audioPath, userId: userId, isVideo: false);
    }
    if (videoPath != null) {
      videoUrl = await _evidenceService.uploadEvidence(localPath: videoPath, userId: userId, isVideo: true);
    }

    await _firestore.collection(AppConstants.sosAlertsCollection).doc(_activeAlertId).update({
      'status': wasFalseAlarm ? 'falseAlarm' : 'resolved',
      if (audioUrl != null) 'audioEvidenceUrl': audioUrl,
      if (videoUrl != null) 'videoEvidenceUrl': videoUrl,
    });

    _activeAlertId = null;
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchAlert(String alertId) {
    return _firestore.collection(AppConstants.sosAlertsCollection).doc(alertId).snapshots();
  }

  void dispose() {
    _liveTrackingSub?.cancel();
  }
}
