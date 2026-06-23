import 'dart:io';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/services/api_service.dart';
import '../../data/services/history_service.dart';
import '../../data/models/disease_result_model.dart';
import '../../core/utils/app_routes.dart';

class DiseaseController extends GetxController {
  final _api = Get.find<ApiService>();
  final _history = Get.find<HistoryService>();
  final _picker = ImagePicker();

  final Rx<File?> selectedImage = Rx<File?>(null);
  final RxString selectedCrop = ''.obs;
  final RxBool isLoading = false.obs;
  final RxString loadingStep = ''.obs;

  Rx<DiseaseResultModel?> result = Rx<DiseaseResultModel?>(null);

  Future<void> pickFromGallery() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked != null) selectedImage.value = File(picked.path);
  }

  Future<void> pickFromCamera() async {
    final picked = await _picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (picked != null) selectedImage.value = File(picked.path);
  }

  void removeImage() => selectedImage.value = null;

  Future<void> analyzeDisease() async {
    if (selectedImage.value == null) return;
    isLoading.value = true;

    // Step 1
    loadingStep.value = 'Processing image...';
    await Future.delayed(const Duration(milliseconds: 800));

    // Step 2
    loadingStep.value = '🧠 Running AI model...';

    DiseaseResultModel? res;

    // Call real API
    res = await _api.detectDisease(
      imageFile: selectedImage.value!,
      cropType: selectedCrop.value,
    );

    if (res == null) {
      // Step 3 (Failed)
      loadingStep.value = 'Failed to analyze crop.';
      await Future.delayed(const Duration(milliseconds: 600));
      isLoading.value = false;
      return; 
    }

    // Step 3 (Success)
    loadingStep.value = 'Generating report...';
    await Future.delayed(const Duration(milliseconds: 600));

    result.value = res;
    await _history.saveDisease(res);

    isLoading.value = false;
    Get.toNamed(AppRoutes.diseaseResult);
  }

  void reset() {
    selectedImage.value = null;
    selectedCrop.value = '';
    result.value = null;
  }
}
