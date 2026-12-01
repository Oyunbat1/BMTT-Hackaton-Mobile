import 'package:get/get.dart';

import '../logic/management_logic.dart';

class ManagementBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ManagementLogic>(() => ManagementLogic());
  }
}
