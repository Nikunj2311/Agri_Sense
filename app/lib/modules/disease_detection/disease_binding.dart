import 'package:get/get.dart';
import 'disease_controller.dart';

class DiseaseBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => DiseaseController());
  }
}
