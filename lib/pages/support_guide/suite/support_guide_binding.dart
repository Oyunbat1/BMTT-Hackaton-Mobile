import 'package:get/get.dart';

import '../logic/support_guide_logic.dart';

class SupportGuideBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SupportGuideLogic>(() => SupportGuideLogic());
  }
}
