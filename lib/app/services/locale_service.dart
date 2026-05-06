import 'dart:ui';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleService extends GetxService {
  static const _key = 'locale';
  static const defaultLocale = Locale('en', 'US');

  static const Map<String, String> supportedLocales = {
    'en_US': 'English',
    'hi_IN': 'हिंदी',
    'pa_IN': 'ਪੰਜਾਬੀ',
  };

  final RxString currentCode = 'en_US'.obs;

  static Future<LocaleService> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key) ?? 'en_US';
    final service = LocaleService();
    service.currentCode.value = saved;
    return service;
  }

  Future<void> changeLocale(String code) async {
    currentCode.value = code;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, code);
    final parts = code.split('_');
    Get.updateLocale(Locale(parts[0], parts.length > 1 ? parts[1] : null));
  }

  static Locale localeFromCode(String code) {
    final parts = code.split('_');
    return Locale(parts[0], parts.length > 1 ? parts[1] : null);
  }
}
