import 'package:get/get.dart';

import '../../../app/model/report_model.dart';
import '../../../app/routes/app_routes.dart';

class MyReportsPages {
  static void openReport(Report report) => Get.toNamed<void>(Routes.report(report.id));

  static void openComplaint() => Get.toNamed<void>(Routes.complaint);
}
