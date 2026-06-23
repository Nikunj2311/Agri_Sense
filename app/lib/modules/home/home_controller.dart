// lib/modules/home/home_controller.dart

import 'package:get/get.dart';
import '../../data/services/api_service.dart';
import '../../core/utils/app_routes.dart';

class HomeController extends GetxController {
  final _api = Get.find<ApiService>();
  final RxBool isBackendLive = false.obs;

  @override
  void onInit() {
    super.onInit();
    _checkBackendStatus();
  }

  void _checkBackendStatus() async {
    final alive = await _api.checkHealth();
    isBackendLive.value = alive;
  }

  void goToDetect() => Get.toNamed(AppRoutes.disease);
  void goToPredict() => Get.toNamed(AppRoutes.yield_);
  void goToHistory() => Get.toNamed(AppRoutes.history);
}
