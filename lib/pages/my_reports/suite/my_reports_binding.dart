import 'package:get/get.dart';

import '../logic/my_reports_logic.dart';

/// "Миний хүсэлт" is a tab, so the student home binding calls this.
class MyReportsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MyReportsLogic>(() => MyReportsLogic());
  }
}
