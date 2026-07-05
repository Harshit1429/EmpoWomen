import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:empower/core/constants/app_constants.dart';
import 'package:empower/data/models/trusted_contact_model.dart';

class ContactsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _contactsRef(String userId) => _firestore
      .collection(AppConstants.usersCollection)
      .doc(userId)
      .collection(AppConstants.contactsSubcollection);

  Stream<List<TrustedContactModel>> watchContacts(String userId) {
    return _contactsRef(userId).orderBy('priority').snapshots().map(
          (snap) => snap.docs.map((d) => TrustedContactModel.fromMap(d.data())).toList(),
        );
  }

  Future<List<TrustedContactModel>> getContacts(String userId) async {
    final snap = await _contactsRef(userId).orderBy('priority').get();
    return snap.docs.map((d) => TrustedContactModel.fromMap(d.data())).toList();
  }

  Future<void> addContact(String userId, TrustedContactModel contact) async {
    await _contactsRef(userId).doc(contact.id).set(contact.toMap());
  }

  Future<void> updateContact(String userId, TrustedContactModel contact) async {
    await _contactsRef(userId).doc(contact.id).update(contact.toMap());
  }

  Future<void> deleteContact(String userId, String contactId) async {
    await _contactsRef(userId).doc(contactId).delete();
  }
}
