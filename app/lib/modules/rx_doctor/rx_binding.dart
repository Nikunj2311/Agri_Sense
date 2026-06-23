import 'package:get/get.dart';
import 'rx_controller.dart';

class RxBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CropRxController>(() => CropRxController());
  }
}
