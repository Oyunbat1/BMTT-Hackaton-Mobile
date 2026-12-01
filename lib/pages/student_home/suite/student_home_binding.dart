import 'package:get/get.dart';

import '../logic/student_home_logic.dart';

class StudentHomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StudentHomeLogic>(() => StudentHomeLogic());
  }
}
