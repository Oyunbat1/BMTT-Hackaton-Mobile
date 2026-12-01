import 'package:get/get.dart';

import '../../settings/suite/settings_binding.dart';
import '../logic/staff_home_logic.dart';

class StaffHomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StaffHomeLogic>(() => StaffHomeLogic());
    SettingsBinding().dependencies();
  }
}
