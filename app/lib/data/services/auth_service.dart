import 'package:get/get.dart';

class AuthService extends GetxService {
  final RxBool isSignedIn = false.obs;
  final RxString userEmail = ''.obs;

  bool get isAuthenticated => isSignedIn.value;

  Future<bool> signIn({required String email, required String password}) async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (email.isEmpty || password.isEmpty) {
      return false;
    }

    if (password.length < 6) {
      return false;
    }

    // Mock authentication behavior. Replace with real backend API calls as needed.
    isSignedIn.value = true;
    userEmail.value = email;
    return true;
  }

  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 250));
    isSignedIn.value = false;
    userEmail.value = '';
  }
}
