import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:empower/core/constants/app_constants.dart';
import 'package:empower/data/models/incident_model.dart';

class IncidentRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _ref =>
      _firestore.collection(AppConstants.incidentsCollection);

  Future<void> reportIncident(IncidentModel incident) async {
    await _ref.doc(incident.id).set(incident.toMap());
  }

  Stream<List<IncidentModel>> watchNearbyIncidents({
    required double lat,
    required double lng,
    double radiusDegrees = 0.05,
  }) {
    return _ref
        .where('latitude', isGreaterThan: lat - radiusDegrees)
        .where('latitude', isLessThan: lat + radiusDegrees)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => IncidentModel.fromMap(d.data()))
            .where((i) => (i.longitude - lng).abs() <= radiusDegrees)
            .toList());
  }

  Future<void> upvote(String incidentId) async {
    await _ref.doc(incidentId).update({'upvotes': FieldValue.increment(1)});
  }
}
