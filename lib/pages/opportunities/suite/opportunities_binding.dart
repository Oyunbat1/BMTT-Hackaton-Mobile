import 'package:get/get.dart';

import '../logic/opportunities_logic.dart';

/// Part of the student and staff home bindings, since "Боломж" is one of their tabs.
class OpportunitiesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OpportunitiesLogic>(() => OpportunitiesLogic(), fenix: true);
  }
}
