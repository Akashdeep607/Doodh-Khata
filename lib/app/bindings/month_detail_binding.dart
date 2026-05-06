import 'package:get/get.dart';
import '../controllers/month_detail_controller.dart';

class MonthDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MonthDetailController>(() => MonthDetailController());
  }
}
