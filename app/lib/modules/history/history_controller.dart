// lib/modules/history/history_controller.dart
import 'package:get/get.dart';
import '../../data/services/history_service.dart';

class HistoryController extends GetxController {
  final HistoryService service = Get.find<HistoryService>();

  Future<void> clearAll() async {
    await service.clearHistory();
    Get.snackbar('Done', 'History cleared', snackPosition: SnackPosition.BOTTOM);
  }
}
