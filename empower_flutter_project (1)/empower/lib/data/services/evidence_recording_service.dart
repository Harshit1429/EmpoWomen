import 'dart:io';
import 'package:camera/camera.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:empower/core/constants/app_constants.dart';
import 'package:logger/logger.dart';
import 'package:uuid/uuid.dart';

class EvidenceRecordingService {
  final AudioRecorder _audioRecorder = AudioRecorder();
  CameraController? _cameraController;
  final Logger _logger = Logger();
  final Uuid _uuid = const Uuid();

  String? _currentAudioPath;
  bool _isRecordingVideo = false;

  Future<void> startAudioRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final dir = await getTemporaryDirectory();
        _currentAudioPath = '${dir.path}/sos_audio_${_uuid.v4()}.m4a';
        await _audioRecorder.start(const RecordConfig(), path: _currentAudioPath!);
        _logger.i('Audio evidence recording started');
      }
    } catch (e) {
      _logger.e('startAudioRecording failed: $e');
    }
  }

  Future<String?> stopAudioRecording() async {
    try {
      return await _audioRecorder.stop();
    } catch (e) {
      _logger.e('stopAudioRecording failed: $e');
      return null;
    }
  }

  Future<void> startVideoRecording() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;
      final rearCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      _cameraController = CameraController(rearCamera, ResolutionPreset.medium, enableAudio: true);
      await _cameraController!.initialize();
      await _cameraController!.startVideoRecording();
      _isRecordingVideo = true;
      _logger.i('Video evidence recording started');
    } catch (e) {
      _logger.e('startVideoRecording failed (falling back to audio only): $e');
      _isRecordingVideo = false;
    }
  }

  Future<String?> stopVideoRecording() async {
    if (!_isRecordingVideo || _cameraController == null) return null;
    try {
      final file = await _cameraController!.stopVideoRecording();
      _isRecordingVideo = false;
      await _cameraController!.dispose();
      _cameraController = null;
      return file.path;
    } catch (e) {
      _logger.e('stopVideoRecording failed: $e');
      return null;
    }
  }

  Future<String?> uploadEvidence({required String localPath, required String userId, required bool isVideo}) async {
    try {
      final file = File(localPath);
      if (!file.existsSync()) return null;
      final folder = isVideo ? AppConstants.evidenceVideoPath : AppConstants.evidenceAudioPath;
      final ref = FirebaseStorage.instance.ref().child('$folder/$userId/${_uuid.v4()}${isVideo ? '.mp4' : '.m4a'}');
      final task = await ref.putFile(file);
      return await task.ref.getDownloadURL();
    } catch (e) {
      _logger.e('uploadEvidence failed: $e');
      return null;
    }
  }

  void dispose() {
    _cameraController?.dispose();
  }
}
