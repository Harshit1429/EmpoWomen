class TrustedContactModel {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String relation;
  final bool notifyOnSos;
  final bool notifyOnGeofence;
  final int priority;

  TrustedContactModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.relation = 'Other',
    this.notifyOnSos = true,
    this.notifyOnGeofence = false,
    this.priority = 1,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'relation': relation,
        'notifyOnSos': notifyOnSos,
        'notifyOnGeofence': notifyOnGeofence,
        'priority': priority,
      };

  factory TrustedContactModel.fromMap(Map<String, dynamic> map) =>
      TrustedContactModel(
        id: map['id'] ?? '',
        name: map['name'] ?? '',
        phone: map['phone'] ?? '',
        email: map['email'],
        relation: map['relation'] ?? 'Other',
        notifyOnSos: map['notifyOnSos'] ?? true,
        notifyOnGeofence: map['notifyOnGeofence'] ?? false,
        priority: map['priority'] ?? 1,
      );
}
