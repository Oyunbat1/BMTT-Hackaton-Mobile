import 'package:get/get.dart';

import '../../opportunities/suite/opportunities_binding.dart';
import '../../settings/suite/settings_binding.dart';
import '../logic/staff_home_logic.dart';

class StaffHomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StaffHomeLogic>(() => StaffHomeLogic());
    SettingsBinding().dependencies();
    OpportunitiesBinding().dependencies();
  }
}
