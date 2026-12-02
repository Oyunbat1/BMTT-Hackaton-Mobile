import 'package:get/get.dart';

import '../logic/staff_report_logic.dart';

class StaffReportBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StaffReportLogic>(() => StaffReportLogic());
  }
}
