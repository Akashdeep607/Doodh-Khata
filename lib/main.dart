import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app/bindings/add_edit_binding.dart';
import 'app/bindings/home_binding.dart';
import 'app/bindings/initial_binding.dart';
import 'app/bindings/month_detail_binding.dart';
import 'app/bindings/settings_binding.dart';
import 'app/constants/app_routes.dart';
import 'app/localization/app_translations.dart';
import 'app/services/connectivity_service.dart';
import 'app/services/locale_service.dart';
import 'app/services/tts_service.dart';
import 'app/views/no_internet_overlay.dart';
import 'app/views/add_edit_view.dart';
import 'app/views/home_view.dart';
import 'app/views/login_view.dart';
import 'app/views/month_detail_view.dart';
import 'app/views/settings_view.dart';
import 'app/views/splash_view.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final localeService = await LocaleService.init();
  Get.put<LocaleService>(localeService, permanent: true);
  Get.put<ConnectivityService>(ConnectivityService(), permanent: true);
  Get.put<TtsService>(await TtsService().init(), permanent: true);
  runApp(DoodhKhataApp(
      locale: LocaleService.localeFromCode(localeService.currentCode.value)));
}

class DoodhKhataApp extends StatelessWidget {
  final Locale locale;
  const DoodhKhataApp({super.key, required this.locale});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Doodh-Khata',
      debugShowCheckedModeBanner: false,
      translations: AppTranslations(),
      locale: locale,
      fallbackLocale: const Locale('en', 'US'),
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        textTheme: GoogleFonts.mulishTextTheme(),
        appBarTheme: AppBarTheme(
          titleTextStyle: GoogleFonts.mulish(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      builder: (context, child) => Obx(() {
        final connected =
            Get.find<ConnectivityService>().isConnected.value;
        return Stack(
          children: [
            child!,
            if (!connected) const NoInternetOverlay(),
          ],
        );
      }),
      initialBinding: InitialBinding(),
      initialRoute: AppRoutes.splash,
      getPages: [
        GetPage(
          name: AppRoutes.splash,
          page: () => const SplashView(),
        ),
        GetPage(
          name: AppRoutes.login,
          page: () => const LoginView(),
        ),
        GetPage(
          name: AppRoutes.home,
          page: () => const HomeView(),
          binding: HomeBinding(),
        ),
        GetPage(
          name: AppRoutes.monthDetail,
          page: () => const MonthDetailView(),
          binding: MonthDetailBinding(),
        ),
        GetPage(
          name: AppRoutes.addEdit,
          page: () => const AddEditView(),
          binding: AddEditBinding(),
        ),
        GetPage(
          name: AppRoutes.settings,
          page: () => const SettingsView(),
          binding: SettingsBinding(),
        ),
      ],
    );
  }
}
