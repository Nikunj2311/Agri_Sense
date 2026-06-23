import 'package:get/get.dart';
import 'yield_controller.dart';

class YieldBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => YieldController());
  }
}
