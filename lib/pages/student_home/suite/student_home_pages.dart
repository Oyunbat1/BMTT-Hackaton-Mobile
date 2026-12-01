import 'package:get/get.dart';

import '../../../app/model/report_model.dart';
import '../../../app/routes/app_routes.dart';

class StudentHomePages {
  // TODO(day3): Routes.sosCreate once the SOS create module exists.
  static void openSosCreate() => _soon('SOS илгээх');

  // TODO(day5): Routes.reportDetail.
  static void openReport(Report report) => _soon(report.refCode);

  static void goLogin() => Get.offAllNamed<void>(Routes.login);

  static void _soon(String what) =>
      Get.snackbar(what, 'Энэ хэсэг удахгүй нэмэгдэнэ', snackPosition: SnackPosition.BOTTOM);
}
