enum IncidentCategory {
  harassment,
  stalking,
  poorLighting,
  suspiciousActivity,
  theft,
  assault,
  other,
}

class IncidentModel {
  final String id;
  final String reporterId;
  final double latitude;
  final double longitude;
  final IncidentCategory category;
  final String description;
  final DateTime timestamp;
  final bool isAnonymous;
  final int upvotes;

  IncidentModel({
    required this.id,
    required this.reporterId,
    required this.latitude,
    required this.longitude,
    required this.category,
    required this.description,
    DateTime? timestamp,
    this.isAnonymous = true,
    this.upvotes = 0,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'reporterId': isAnonymous ? 'anonymous' : reporterId,
        'latitude': latitude,
        'longitude': longitude,
        'category': category.name,
        'description': description,
        'timestamp': timestamp.toIso8601String(),
        'isAnonymous': isAnonymous,
        'upvotes': upvotes,
      };

  factory IncidentModel.fromMap(Map<String, dynamic> map) => IncidentModel(
        id: map['id'] ?? '',
        reporterId: map['reporterId'] ?? 'anonymous',
        latitude: (map['latitude'] ?? 0.0).toDouble(),
        longitude: (map['longitude'] ?? 0.0).toDouble(),
        category: IncidentCategory.values.firstWhere(
          (e) => e.name == map['category'],
          orElse: () => IncidentCategory.other,
        ),
        description: map['description'] ?? '',
        timestamp: map['timestamp'] != null
            ? DateTime.tryParse(map['timestamp']) ?? DateTime.now()
            : DateTime.now(),
        isAnonymous: map['isAnonymous'] ?? true,
        upvotes: map['upvotes'] ?? 0,
      );
}
