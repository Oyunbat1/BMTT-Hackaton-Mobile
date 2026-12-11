import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../state/onboarding_state.dart';
import '../suite/onboarding_pages.dart';

/// Three intro slides from the HeyBro! prototype. Shown on every launch while logged out, and from
/// "Аппын заавар" (then [isReplay] is true and finishing just goes back).
class OnboardingLogic extends GetxController {
  static const int slideCount = 3;

  final OnboardingState state = OnboardingState();
  final PageController pages = PageController();
  final bool isReplay = Get.arguments == 'replay';

  bool get isLast => state.index.value == slideCount - 1;

  @override
  void onClose() {
    pages.dispose();
    super.onClose();
  }

  void onPageChanged(int i) => state.index.value = i;

  void goTo(int i) {
    final bool reduceMotion = Get.context != null && MediaQuery.of(Get.context!).disableAnimations;
    if (reduceMotion) {
      pages.jumpToPage(i);
    } else {
      pages.animateToPage(i, duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic);
    }
  }

  void next() => isLast ? finish() : goTo(state.index.value + 1);

  void previous() {
    if (state.index.value > 0) goTo(state.index.value - 1);
  }

  void finish() => isReplay ? OnboardingPages.back() : OnboardingPages.goLogin();
}
