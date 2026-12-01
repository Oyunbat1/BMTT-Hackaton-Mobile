import 'package:get/get.dart';

import '../logic/settings_logic.dart';

/// Settings is a tab, so the home bindings call this.
class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SettingsLogic>(() => SettingsLogic());
  }
}
