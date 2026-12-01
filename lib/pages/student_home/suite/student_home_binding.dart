import 'package:get/get.dart';

import '../../settings/suite/settings_binding.dart';
import '../logic/student_home_logic.dart';

class StudentHomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StudentHomeLogic>(() => StudentHomeLogic());
    SettingsBinding().dependencies();
  }
}
