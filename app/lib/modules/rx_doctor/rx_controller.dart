import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/services/api_service.dart';
import '../../data/models/treatment_model.dart';

class CropRxController extends GetxController {
  final ApiService _api = Get.find<ApiService>();

  final cropController = TextEditingController();
  final symptomController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final Rx<String?> treatmentResult = Rx<String?>(null);

  @override
  void onClose() {
    cropController.dispose();
    symptomController.dispose();
    super.onClose();
  }

  Future<void> generatePrescription() async {
    final crop = cropController.text.trim();
    final symptoms = symptomController.text.trim();

    errorMessage.value = '';

    if (crop.isEmpty || symptoms.isEmpty) {
      errorMessage.value = 'Please provide both Crop Name and Symptoms/Disease description.';
      return;
    }

    isLoading.value = true;
    treatmentResult.value = null;

    final request = TreatmentRequest(cropType: crop, diseaseInfo: symptoms);
    
    // Call real API
    TreatmentResponse? response = await _api.generateTreatmentPlan(request);
    
    if (response == null) {
      // Fallback: If backend is not available, simulate delay and provide mock
      await Future.delayed(const Duration(seconds: 2));
      response = TreatmentResponse.mock();
    }

    treatmentResult.value = response.treatmentPlan;
    isLoading.value = false;
  }

  void resetForm() {
    cropController.clear();
    symptomController.clear();
    treatmentResult.value = null;
    errorMessage.value = '';
  }
}
