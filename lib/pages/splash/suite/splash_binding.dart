import 'package:get/get.dart';

import '../logic/splash_logic.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    // put (not lazyPut): the logic must start immediately to run the session check.
    Get.put<SplashLogic>(SplashLogic());
  }
}
