import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';

class NotificationsPages {
  /// A student opens their own report screen; staff open the staff report screen.
  static void openReport(int reportId, {required bool isStudent}) =>
      Get.toNamed<void>(isStudent ? Routes.report(reportId) : Routes.staffReport(reportId));

  static void back() => Get.back<void>();
}
