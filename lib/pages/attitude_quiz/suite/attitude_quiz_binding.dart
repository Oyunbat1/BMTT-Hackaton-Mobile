import 'package:get/get.dart';

import '../logic/attitude_quiz_logic.dart';

class AttitudeQuizBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AttitudeQuizLogic>(() => AttitudeQuizLogic());
  }
}
