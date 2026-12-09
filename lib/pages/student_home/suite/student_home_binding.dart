import 'package:get/get.dart';

import '../../my_reports/suite/my_reports_binding.dart';
import '../../opportunities/suite/opportunities_binding.dart';
import '../../settings/suite/settings_binding.dart';
import '../logic/student_home_logic.dart';

class StudentHomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StudentHomeLogic>(() => StudentHomeLogic());
    SettingsBinding().dependencies();
    OpportunitiesBinding().dependencies();
    MyReportsBinding().dependencies();
  }
}
