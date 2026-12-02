import 'package:get/get.dart';

import '../logic/report_detail_logic.dart';

class ReportDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ReportDetailLogic>(() => ReportDetailLogic());
  }
}
