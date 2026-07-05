enum SosTriggerType { manual, shake, voice, fakeCallPanic, geofence }

enum SosStatus { active, resolved, falseAlarm }

class SosAlertModel {
  final String id;
  final String userId;
  final String userName;
  final double latitude;
  final double longitude;
  final String? address;
  final DateTime timestamp;
  final SosTriggerType triggerType;
  final SosStatus status;
  final String? audioEvidenceUrl;
  final String? videoEvidenceUrl;
  final List<String> notifiedContactIds;

  SosAlertModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.latitude,
    required this.longitude,
    this.address,
    DateTime? timestamp,
    this.triggerType = SosTriggerType.manual,
    this.status = SosStatus.active,
    this.audioEvidenceUrl,
    this.videoEvidenceUrl,
    this.notifiedContactIds = const [],
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
        'timestamp': timestamp.toIso8601String(),
        'triggerType': triggerType.name,
        'status': status.name,
        'audioEvidenceUrl': audioEvidenceUrl,
        'videoEvidenceUrl': videoEvidenceUrl,
        'notifiedContactIds': notifiedContactIds,
      };

  factory SosAlertModel.fromMap(Map<String, dynamic> map) => SosAlertModel(
        id: map['id'] ?? '',
        userId: map['userId'] ?? '',
        userName: map['userName'] ?? '',
        latitude: (map['latitude'] ?? 0.0).toDouble(),
        longitude: (map['longitude'] ?? 0.0).toDouble(),
        address: map['address'],
        timestamp: map['timestamp'] != null
            ? DateTime.tryParse(map['timestamp']) ?? DateTime.now()
            : DateTime.now(),
        triggerType: SosTriggerType.values.firstWhere(
          (e) => e.name == map['triggerType'],
          orElse: () => SosTriggerType.manual,
        ),
        status: SosStatus.values.firstWhere(
          (e) => e.name == map['status'],
          orElse: () => SosStatus.active,
        ),
        audioEvidenceUrl: map['audioEvidenceUrl'],
        videoEvidenceUrl: map['videoEvidenceUrl'],
        notifiedContactIds: List<String>.from(map['notifiedContactIds'] ?? []),
      );
}
