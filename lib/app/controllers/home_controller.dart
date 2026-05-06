import 'package:get/get.dart';
import '../constants/app_routes.dart';
import '../models/month_model.dart';
import '../services/firestore_service.dart';
import 'auth_controller.dart';

class HomeController extends GetxController {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthController _authController = Get.find<AuthController>();

  final RxList<MonthModel> months = <MonthModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxInt selectedYear = DateTime.now().year.obs;

  List<int> get availableYears {
    final years = months.map((m) => m.year).toSet()
      ..add(DateTime.now().year);
    return years.toList()..sort((a, b) => b.compareTo(a));
  }

  List<MonthModel> get filteredMonths =>
      months.where((m) => m.year == selectedYear.value).toList();

  void selectYear(int year) => selectedYear.value = year;

  @override
  void onInit() {
    super.onInit();
    _listenToMonths();
  }

  void _listenToMonths() {
    final uid = _authController.userId;
    if (uid.isEmpty) return;

    _firestoreService.watchMonths(uid).listen(
      (data) {
        months.value = data;
        isLoading.value = false;
      },
      onError: (_) => isLoading.value = false,
    );
  }

  void navigateToMonthDetail(MonthModel month) {
    Get.toNamed(AppRoutes.monthDetail, arguments: month);
  }

  void navigateToAddRecord() {
    Get.toNamed(AppRoutes.addEdit);
  }

  void navigateToSettings() {
    Get.toNamed(AppRoutes.settings);
  }

  void logout() {
    Get.find<AuthController>().signOut();
  }
}
