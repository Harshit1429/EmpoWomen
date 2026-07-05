import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String? bloodGroup;
  final String? medicalNotes;
  final String? profileImageUrl;
  final String? address;
  final DateTime createdAt;
  final double shakeThreshold;
  final bool voiceActivationEnabled;
  final bool autoRecordEnabled;
  final String preferredLanguage;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    this.bloodGroup,
    this.medicalNotes,
    this.profileImageUrl,
    this.address,
    DateTime? createdAt,
    this.shakeThreshold = 15.0,
    this.voiceActivationEnabled = false,
    this.autoRecordEnabled = true,
    this.preferredLanguage = 'en',
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'email': email,
        'phone': phone,
        'bloodGroup': bloodGroup,
        'medicalNotes': medicalNotes,
        'profileImageUrl': profileImageUrl,
        'address': address,
        'createdAt': createdAt.toIso8601String(),
        'shakeThreshold': shakeThreshold,
        'voiceActivationEnabled': voiceActivationEnabled,
        'autoRecordEnabled': autoRecordEnabled,
        'preferredLanguage': preferredLanguage,
      };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        uid: map['uid'] ?? '',
        name: map['name'] ?? '',
        email: map['email'] ?? '',
        phone: map['phone'] ?? '',
        bloodGroup: map['bloodGroup'],
        medicalNotes: map['medicalNotes'],
        profileImageUrl: map['profileImageUrl'],
        address: map['address'],
        createdAt: map['createdAt'] != null
            ? DateTime.tryParse(map['createdAt']) ?? DateTime.now()
            : DateTime.now(),
        shakeThreshold: (map['shakeThreshold'] ?? 15.0).toDouble(),
        voiceActivationEnabled: map['voiceActivationEnabled'] ?? false,
        autoRecordEnabled: map['autoRecordEnabled'] ?? true,
        preferredLanguage: map['preferredLanguage'] ?? 'en',
      );

  factory UserModel.fromSnapshot(DocumentSnapshot snap) =>
      UserModel.fromMap(snap.data() as Map<String, dynamic>);

  UserModel copyWith({
    String? name,
    String? phone,
    String? bloodGroup,
    String? medicalNotes,
    String? profileImageUrl,
    String? address,
    double? shakeThreshold,
    bool? voiceActivationEnabled,
    bool? autoRecordEnabled,
    String? preferredLanguage,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      medicalNotes: medicalNotes ?? this.medicalNotes,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      address: address ?? this.address,
      createdAt: createdAt,
      shakeThreshold: shakeThreshold ?? this.shakeThreshold,
      voiceActivationEnabled:
          voiceActivationEnabled ?? this.voiceActivationEnabled,
      autoRecordEnabled: autoRecordEnabled ?? this.autoRecordEnabled,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
    );
  }
}
