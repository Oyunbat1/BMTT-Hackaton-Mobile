import 'package:get/get.dart';

import '../logic/staff_inbox_logic.dart';

class StaffInboxBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StaffInboxLogic>(() => StaffInboxLogic());
  }
}
