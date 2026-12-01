import 'package:get/get.dart';

import '../../../app/model/report_model.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/widget/app_feedback.dart';

class ManagementPages {
  // TODO: report detail route.
  static void openReport(Report report) => AppFeedback.soon(report.refCode);

  static void goLogin() => Get.offAllNamed<void>(Routes.login);
}
