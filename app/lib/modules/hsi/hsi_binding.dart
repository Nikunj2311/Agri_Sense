import 'package:get/get.dart';
import 'hsi_controller.dart';

class HsiBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HsiController());
  }
}
