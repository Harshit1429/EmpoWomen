import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import 'package:empower/data/models/incident_model.dart';
import 'package:empower/data/repositories/incident_repository.dart';
import 'package:empower/data/services/location_service.dart';
import 'package:empower/presentation/controllers/auth_controller.dart';

class IncidentController extends GetxController {
  final IncidentRepository _repository = IncidentRepository();
  final LocationService _locationService = LocationService();

  final RxList<IncidentModel> nearbyIncidents = <IncidentModel>[].obs;
  final Rx<double?> currentLat = Rx<double?>(null);
  final Rx<double?> currentLng = Rx<double?>(null);

  @override
  void onInit() {
    super.onInit();
    _initLocationAndWatch();
  }

  Future<void> _initLocationAndWatch() async {
    final pos = await _locationService.getCurrentPosition();
    if (pos == null) return;
    currentLat.value = pos.latitude;
    currentLng.value = pos.longitude;
    _repository.watchNearbyIncidents(lat: pos.latitude, lng: pos.longitude).listen((list) => nearbyIncidents.assignAll(list));
  }

  Future<void> reportIncident({required IncidentCategory category, required String description, bool isAnonymous = true}) async {
    final uid = Get.find<AuthController>().currentUser.value?.uid ?? 'anonymous';
    final pos = await _locationService.getCurrentPosition();
    if (pos == null) return;
    final incident = IncidentModel(
      id: const Uuid().v4(),
      reporterId: uid,
      latitude: pos.latitude,
      longitude: pos.longitude,
      category: category,
      description: description,
      isAnonymous: isAnonymous,
    );
    await _repository.reportIncident(incident);
  }

  Future<void> upvoteIncident(String incidentId) => _repository.upvote(incidentId);
}
