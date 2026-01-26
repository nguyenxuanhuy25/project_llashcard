import 'package:get/get.dart';
import 'en.dart';
import 'vi.dart';
import 'jp.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en_US': en,
        'vi_VN': vi,
        'ja_JP': jp,
      };
}
