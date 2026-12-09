import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';

class MoodCheckPages {
  static void close() => Get.back<void>();

  /// Replaces the mood check with the help form, so "back" from the form returns home.
  static void openHelpForm() => Get.offNamed<void>(Routes.complaint, arguments: <String, String>{'kind': 'help'});
}
