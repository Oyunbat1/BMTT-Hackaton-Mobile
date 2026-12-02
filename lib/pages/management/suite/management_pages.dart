import 'package:get/get.dart';

import '../../../app/model/report_model.dart';
import '../../../app/routes/app_routes.dart';

class ManagementPages {
  static Future<void> openReport(Report report) async {
    await Get.toNamed<void>(Routes.staffReport(report.id));
  }

  static void goLogin() => Get.offAllNamed<void>(Routes.login);
}
