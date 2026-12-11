import 'package:get/get.dart';

import '../logic/onboarding_logic.dart';

class OnboardingBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut<OnboardingLogic>(OnboardingLogic.new);
}
