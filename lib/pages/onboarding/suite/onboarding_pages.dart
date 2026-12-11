import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';

class OnboardingPages {
  static void goLogin() => Get.offAllNamed<void>(Routes.login);

  static void back() => Get.back<void>();
}
