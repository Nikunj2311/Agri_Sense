import 'dart:io';
import 'package:file_picker/file_picker.dart' as fp;
import 'package:get/get.dart';
import '../../data/services/api_service.dart';
import '../../data/models/hsi_result_model.dart';
import '../../core/utils/app_routes.dart';

class HsiController extends GetxController {
  final _api = Get.find<ApiService>();

  final Rx<File?> selectedFile = Rx<File?>(null);
  final RxBool isLoading = false.obs;
  final RxString loadingStep = ''.obs;

  Rx<HsiResultModel?> result = Rx<HsiResultModel?>(null);

  Future<void> pickNpyFile() async {
    fp.FilePickerResult? result = await fp.FilePicker.pickFiles(
      type: fp.FileType.any,
    );

    if (result != null && result.files.single.path != null) {
      if (result.files.single.name.endsWith('.npy')) {
        selectedFile.value = File(result.files.single.path!);
      } else {
        Get.snackbar('Invalid File', 'Please select a .npy file');
      }
    }
  }

  void removeFile() => selectedFile.value = null;

  Future<void> analyzeCube() async {
    if (selectedFile.value == null) return;
    isLoading.value = true;

    loadingStep.value = 'Preparing hypercube...';
    await Future.delayed(const Duration(milliseconds: 600));

    loadingStep.value = '🛰️ Analyzing with 3D-CNN...';

    HsiResultModel? res = await _api.analyzeHsiCube(selectedFile.value!);

    if (res == null) {
      loadingStep.value = 'Analysis Failed.';
      await Future.delayed(const Duration(milliseconds: 600));
      isLoading.value = false;
      return;
    }

    loadingStep.value = 'Generating Spatial Map...';
    await Future.delayed(const Duration(milliseconds: 600));

    result.value = res;
    isLoading.value = false;
    Get.toNamed(AppRoutes.hsiResult);
  }

  void reset() {
    selectedFile.value = null;
    result.value = null;
  }
}
