import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import 'package:empower/data/models/trusted_contact_model.dart';
import 'package:empower/data/repositories/contacts_repository.dart';
import 'package:empower/presentation/controllers/auth_controller.dart';

class ContactsController extends GetxController {
  final ContactsRepository _repository = ContactsRepository();
  final RxList<TrustedContactModel> contacts = <TrustedContactModel>[].obs;
  final RxBool isLoading = false.obs;

  String? get _uid => Get.find<AuthController>().currentUser.value?.uid;

  @override
  void onInit() {
    super.onInit();
    _bindStream();
  }

  void _bindStream() {
    final uid = _uid;
    if (uid == null) return;
    _repository.watchContacts(uid).listen((list) {
      contacts.assignAll(list);
    });
  }

  Future<void> addContact({
    required String name,
    required String phone,
    String? email,
    String relation = 'Other',
    int priority = 1,
  }) async {
    final uid = _uid;
    if (uid == null) return;
    final contact = TrustedContactModel(
      id: const Uuid().v4(),
      name: name,
      phone: phone,
      email: email,
      relation: relation,
      priority: priority,
    );
    await _repository.addContact(uid, contact);
  }

  Future<void> updateContact(TrustedContactModel contact) async {
    final uid = _uid;
    if (uid == null) return;
    await _repository.updateContact(uid, contact);
  }

  Future<void> removeContact(String contactId) async {
    final uid = _uid;
    if (uid == null) return;
    await _repository.deleteContact(uid, contactId);
  }

  bool get hasEnoughContacts => contacts.length >= 2;
}
