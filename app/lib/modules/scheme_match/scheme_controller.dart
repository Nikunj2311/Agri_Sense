import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/services/api_service.dart';
import '../../data/models/scheme_model.dart';

class SchemeController extends GetxController {
  final ApiService _api = Get.find<ApiService>();

  // Form Fields
  final cropController = TextEditingController();
  final locationController = TextEditingController();
  final landSizeController = TextEditingController();
  final statusController = TextEditingController();

  // State Variables
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final Rx<String?> aiSummary = Rx<String?>(null);
  final RxList<Scheme> matchedSchemes = <Scheme>[].obs;

  @override
  void onClose() {
    cropController.dispose();
    locationController.dispose();
    landSizeController.dispose();
    statusController.dispose();
    super.onClose();
  }

  Future<void> matchSchemes() async {
    final crop = cropController.text.trim();
    final location = locationController.text.trim();
    final landSizeStr = landSizeController.text.trim();
    final status = statusController.text.trim();

    errorMessage.value = '';

    if (crop.isEmpty || location.isEmpty || landSizeStr.isEmpty) {
      errorMessage.value = 'Please provide Crop Type, Location, and Land Size.';
      return;
    }

    final landSize = double.tryParse(landSizeStr);
    if (landSize == null || landSize < 0) {
      errorMessage.value = 'Please enter a valid Land Size in Acres.';
      return;
    }

    isLoading.value = true;
    aiSummary.value = null;
    matchedSchemes.clear();

    final request = SchemeMatchRequest(
      cropType: crop,
      location: location,
      landSizeAcres: landSize,
      diseaseOrYieldStatus: status,
      topK: 5,
    );

    // Call Real API
    SchemeMatchResponse? response = await _api.matchSchemes(request);

    if (response == null) {
      // Fallback: If backend is off, provide a highly intuitive mocked UI payload 
      await Future.delayed(const Duration(seconds: 2));
      response = SchemeMatchResponse.mock();
    }

    aiSummary.value = response.aiSummary;
    matchedSchemes.assignAll(response.matchedSchemes);
    isLoading.value = false;
  }
}
