import 'package:get/get.dart';

import '../../../app/model/user_model.dart';
import '../../../app/routes/app_routes.dart';

class SplashPages {
  static void goLogin() => Get.offAllNamed<void>(Routes.login);

  static void goOnboarding() => Get.offAllNamed<void>(Routes.onboarding);

  static void goHome(AppUser user) => Get.offAllNamed<void>(Routes.homeFor(user));
}
