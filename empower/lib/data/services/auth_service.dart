import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:empower/core/constants/app_constants.dart';
import 'package:empower/data/models/user_model.dart';
import 'package:logger/logger.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Logger _logger = Logger();

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = credential.user!.uid;
    final userModel = UserModel(uid: uid, name: name, email: email, phone: phone);

    await _firestore.collection(AppConstants.usersCollection).doc(uid).set(userModel.toMap());
    await credential.user!.updateDisplayName(name);
    _logger.i('User signed up: $uid');
    return userModel;
  }

  Future<UserModel> signIn({required String email, required String password}) async {
    final credential = await _auth.signInWithEmailAndPassword(email: email, password: password);
    return getUserProfile(credential.user!.uid);
  }

  Future<UserModel> getUserProfile(String uid) async {
    final doc = await _firestore.collection(AppConstants.usersCollection).doc(uid).get();
    if (!doc.exists) throw Exception('User profile not found');
    return UserModel.fromSnapshot(doc);
  }

  Future<void> updateUserProfile(UserModel user) async {
    await _firestore.collection(AppConstants.usersCollection).doc(user.uid).update(user.toMap());
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> deleteAccount() async {
    final uid = currentUser?.uid;
    if (uid == null) return;
    await _firestore.collection(AppConstants.usersCollection).doc(uid).delete();
    await currentUser?.delete();
  }
}
