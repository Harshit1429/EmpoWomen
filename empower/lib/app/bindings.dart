import 'package:get/get.dart';
import 'package:empower/presentation/controllers/auth_controller.dart';
import 'package:empower/presentation/controllers/sos_controller.dart';
import 'package:empower/presentation/controllers/contacts_controller.dart';
import 'package:empower/presentation/controllers/settings_controller.dart';
import 'package:empower/presentation/controllers/incident_controller.dart';

/// Every controller that needs to survive across the whole app
/// lifecycle (not just one screen) is registered here once, at
/// startup, with `permanent: true` so GetX never disposes it early -
/// losing the SOS controller mid-emergency because a screen popped
/// would be a genuinely dangerous bug.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AuthController(), permanent: true);
    Get.put(SosController(), permanent: true);
    Get.put(ContactsController(), permanent: true);
    Get.put(SettingsController(), permanent: true);
    Get.put(IncidentController(), permanent: true);
  }
}
