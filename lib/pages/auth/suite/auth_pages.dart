import 'package:get/get.dart';

import '../../../app/model/user_model.dart';
import '../../../app/routes/app_routes.dart';

class AuthPages {
  static void goHome(AppUser user) => Get.offAllNamed<void>(Routes.homeFor(user));
}
