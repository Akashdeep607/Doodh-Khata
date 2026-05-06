import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/app_strings.dart';
import '../localization/translation_keys.dart';
import '../services/firestore_service.dart';
import '../services/locale_service.dart';
import 'auth_controller.dart';

class SettingsController extends GetxController {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthController _authController = Get.find<AuthController>();
  final LocaleService _localeService = Get.find<LocaleService>();

  final TextEditingController priceController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  String get currentLocaleCode => _localeService.currentCode.value;

  void changeLanguage(String code) => _localeService.changeLocale(code);

  Future<void> logout() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: Text(TrKeys.logoutConfirmTitle.tr),
        content: Text(TrKeys.logoutConfirmMessage.tr),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(TrKeys.cancel.tr),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text(
              TrKeys.logout.tr,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) _authController.signOut();
  }

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    isLoading.value = true;
    try {
      final price =
          await _firestoreService.getDefaultPrice(_authController.userId);
      priceController.text = price.toString();
    } catch (_) {
      priceController.text = '60.0';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveSettings() async {
    final price = double.tryParse(priceController.text);
    if (price == null || price <= 0) {
      Get.snackbar(
        TrKeys.validPriceSettings.tr,
        '',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isSaving.value = true;
    try {
      await _firestoreService.saveDefaultPrice(_authController.userId, price);
      Get.snackbar(
        AppStrings.savedSuccessfully.tr,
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
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    priceController.dispose();
    super.onClose();
  }
}
