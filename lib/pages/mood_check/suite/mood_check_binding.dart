import 'package:get/get.dart';

import '../logic/mood_check_logic.dart';

class MoodCheckBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MoodCheckLogic>(() => MoodCheckLogic());
  }
}
