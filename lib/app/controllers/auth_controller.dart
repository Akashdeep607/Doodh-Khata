import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../constants/app_routes.dart';
import '../constants/app_strings.dart';
import '../services/auth_service.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();

  final Rx<User?> user = Rx<User?>(null);
  final RxBool isLoading = false.obs;
  bool isSplashComplete = false;

  @override
  void onInit() {
    super.onInit();
    user.bindStream(_authService.authStateChanges);
    ever(user, _handleAuthChange);
  }

  void _handleAuthChange(User? u) {
    if (!isSplashComplete) return;
    if (u != null) {
      Get.offAllNamed(AppRoutes.home);
    } else {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  void navigateAfterSplash() {
    isSplashComplete = true;
    _handleAuthChange(user.value);
  }

  Future<void> signInWithGoogle() async {
    try {
      isLoading.value = true;
      final result = await _authService.signInWithGoogle();
      if (result == null) {
        Get.snackbar(
          AppStrings.signInFailed.tr,
          AppStrings.signInCancelled.tr,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        AppStrings.signInFailed.tr,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut() async {
    try {
      await _authService.signOut();
    } catch (e) {
      Get.snackbar(
        AppStrings.errorOccurred.tr,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  String get userId => user.value?.uid ?? '';
  String get displayName => user.value?.displayName ?? '';
  String get photoURL => user.value?.photoURL ?? '';
  String get email => user.value?.email ?? '';
}
