import 'package:get/get.dart';
import 'languages/en_us.dart';
import 'languages/hi_in.dart';
import 'languages/pa_in.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en_US': enUS,
        'hi_IN': hiIN,
        'pa_IN': paIN,
      };
}
