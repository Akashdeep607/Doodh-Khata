import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/app_routes.dart';
import '../constants/app_strings.dart';
import '../helpers/pdf_helper.dart';
import '../localization/translation_keys.dart';
import '../models/milk_entry_model.dart';
import '../models/month_model.dart';
import '../services/firestore_service.dart';
import 'auth_controller.dart';

class MonthDetailController extends GetxController {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthController _authController = Get.find<AuthController>();

  late MonthModel month;
  final RxList<MilkEntry> entries = <MilkEntry>[].obs;
  final RxBool isLoading = true.obs;

  double get totalLiters => entries.fold(0.0, (sum, e) => sum + e.liters);
  double get totalAmount => entries.fold(0.0, (sum, e) => sum + e.total);

  @override
  void onInit() {
    super.onInit();
    month = Get.arguments as MonthModel;
    _listenToEntries();
  }

  void _listenToEntries() {
    final uid = _authController.userId;
    _firestoreService.watchEntries(uid, month.id).listen(
      (data) {
        entries.value = data;
        isLoading.value = false;
      },
      onError: (_) => isLoading.value = false,
    );
  }

  void navigateToAddRecord() {
    Get.toNamed(AppRoutes.addEdit, arguments: {'month': month});
  }

  void navigateToEditRecord(MilkEntry entry) {
    Get.toNamed(AppRoutes.addEdit,
        arguments: {'month': month, 'entry': entry});
  }

  Future<void> deleteEntry(MilkEntry entry) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: Text(AppStrings.deleteConfirm.tr),
        content: Text(TrKeys.actionUndone.tr),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(AppStrings.no.tr),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text(
              AppStrings.yes.tr,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await _firestoreService.deleteEntry(_authController.userId, entry);
      Get.snackbar(
        AppStrings.deletedSuccessfully.tr,
        '',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        AppStrings.errorOccurred.tr,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> exportPdf() async {
    try {
      await PdfHelper.exportMonthlyReport(month, entries);
    } catch (e) {
      Get.snackbar(
        AppStrings.errorOccurred.tr,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
