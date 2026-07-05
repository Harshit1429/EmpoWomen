import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:empower/data/services/auth_service.dart';
import 'package:empower/data/models/user_model.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();

  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  bool get isLoggedIn => _authService.currentUser != null;

  @override
  void onInit() {
    super.onInit();
    _authService.authStateChanges.listen((user) async {
      if (user != null) {
        try {
          currentUser.value = await _authService.getUserProfile(user.uid);
        } catch (_) {
          currentUser.value = null;
        }
      } else {
        currentUser.value = null;
      }
    });
  }

  Future<bool> signUp({required String name, required String email, required String password, required String phone}) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final user = await _authService.signUp(name: name, email: email, password: password, phone: phone);
      currentUser.value = user;
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage.value = e.message ?? 'Sign up failed';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> signIn({required String email, required String password}) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final user = await _authService.signIn(email: email, password: password);
      currentUser.value = user;
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage.value = e.message ?? 'Sign in failed';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateProfile(UserModel updated) async {
    await _authService.updateUserProfile(updated);
    currentUser.value = updated;
  }

  Future<void> sendPasswordReset(String email) => _authService.sendPasswordReset(email);

  Future<void> signOut() async {
    await _authService.signOut();
    currentUser.value = null;
  }
}
