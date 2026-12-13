import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/config/app_config.dart';
import '../../../app/routes/app_routes.dart';

class SettingsPages {
  static void goLogin() => Get.offAllNamed<void>(Routes.login);

  /// "Аппын заавар": the PDF guide. iOS shows it in an in-app Safari sheet; Android hands it to the browser.
  static Future<void> openGuide() => launchUrl(Uri.parse(AppConfig.guideUrl), mode: LaunchMode.platformDefault);
}
