import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/services/auth_service.dart';

class SignInController extends GetxController {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final isSubmitting = false.obs;

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;

    isSubmitting.value = true;
    final auth = Get.find<AuthService>();

    final success = await auth.signIn(
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
    );

    isSubmitting.value = false;

    if (success) {
      Get.snackbar('Signed in', 'Welcome ${auth.userEmail.value}.', snackPosition: SnackPosition.BOTTOM);
      Get.offAllNamed('/');
    } else {
      Get.snackbar('Authentication failed', 'Please check your credentials and try again.', snackPosition: SnackPosition.BOTTOM);
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
