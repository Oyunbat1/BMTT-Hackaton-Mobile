import 'package:get/get.dart';

import '../logic/report_form_logic.dart';

class ReportFormBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ReportFormLogic>(() => ReportFormLogic());
  }
}
