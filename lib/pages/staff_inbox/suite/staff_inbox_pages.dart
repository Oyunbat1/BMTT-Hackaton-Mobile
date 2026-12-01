import 'package:get/get.dart';

import '../../../app/model/report_model.dart';
import '../../../app/routes/app_routes.dart';

class StaffInboxPages {
  // TODO(day6): Routes.staffReportDetail.
  static void openReport(Report report) =>
      Get.snackbar(report.refCode, 'Дэлгэрэнгүй хэсэг удахгүй нэмэгдэнэ', snackPosition: SnackPosition.BOTTOM);

  static void goLogin() => Get.offAllNamed<void>(Routes.login);
}
