import 'package:get/get.dart';
import '../../data/services/api_service.dart';
import '../../data/services/history_service.dart';
import '../../data/models/yield_result_model.dart';
import '../../core/utils/app_routes.dart';

class YieldController extends GetxController {
  final _api = Get.find<ApiService>();
  final _history = Get.find<HistoryService>();

  final RxBool isLoading = false.obs;
  final RxString loadingStep = ''.obs;
  final RxMap<String, String> errors = <String, String>{}.obs;

  Rx<YieldResultModel?> result = Rx<YieldResultModel?>(null);

  // Form fields
  final RxString crop = ''.obs;
  final RxString area = ''.obs;
  final RxString season = ''.obs;
  final RxString soil = ''.obs;
  final RxString irrigation = ''.obs;
  final RxString fertilizer = ''.obs;
  final RxString rainfall = ''.obs;
  final RxString temperature = ''.obs;
  final RxString humidity = ''.obs;
  final RxString ph = ''.obs;
  final RxString nitrogen = ''.obs;
  final RxString phosphorus = ''.obs;
  final RxString potassium = ''.obs;

  Map<String, dynamic> get formData => {
    'crop': crop.value,
    'area': area.value,
    'season': season.value,
    'soil': soil.value,
    'irrigation': irrigation.value,
    'fertilizer': fertilizer.value,
    'rainfall': rainfall.value,
    'temperature': temperature.value,
    'humidity': humidity.value,
    'ph': ph.value,
    'nitrogen': nitrogen.value,
    'phosphorus': phosphorus.value,
    'potassium': potassium.value,
  };

  bool _validate() {
    errors.clear();
    if (crop.value.isEmpty) errors['crop'] = 'Please select a crop';
    if (area.value.isEmpty || (double.tryParse(area.value) ?? 0) <= 0) errors['area'] = 'Enter a valid area';
    if (season.value.isEmpty) errors['season'] = 'Please select a season';
    if (soil.value.isEmpty) errors['soil'] = 'Please select soil type';
    if (rainfall.value.isEmpty) errors['rainfall'] = 'Enter expected rainfall';
    if (temperature.value.isEmpty) errors['temperature'] = 'Enter average temperature';
    return errors.isEmpty;
  }

  Future<void> predict() async {
    if (!_validate()) return;
    isLoading.value = true;

    loadingStep.value = '📥 Processing parameters...';
    await Future.delayed(const Duration(milliseconds: 700));
    loadingStep.value = '🧠 Running XGBoost model...';

    YieldResultModel? res = await _api.predictYield(formData);
    
    if (res == null) {
      loadingStep.value = 'Failed to predict yield.';
      await Future.delayed(const Duration(milliseconds: 600));
      isLoading.value = false;
      return;
    }

    loadingStep.value = 'Calculating ensemble results...';
    await Future.delayed(const Duration(milliseconds: 600));

    result.value = res;
    await _history.saveYield(res);

    isLoading.value = false;
    Get.toNamed(AppRoutes.yieldResult);
  }

  void reset() {
    crop.value = ''; area.value = ''; season.value = ''; soil.value = '';
    irrigation.value = ''; fertilizer.value = ''; rainfall.value = '';
    temperature.value = ''; humidity.value = ''; ph.value = '';
    nitrogen.value = ''; phosphorus.value = ''; potassium.value = '';
    errors.clear(); result.value = null;
  }
}
