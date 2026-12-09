import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';

class SupportGuidePages {
  static void back() => Get.back<void>();

  /// Opens the report form with the guide's text already filled in. [kind] is 'help' or 'complaint'.
  static void openForm({required String kind, required String description}) =>
      Get.toNamed<void>(Routes.complaint, arguments: <String, String>{'kind': kind, 'description': description});
}
