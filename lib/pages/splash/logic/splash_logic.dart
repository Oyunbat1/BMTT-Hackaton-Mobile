import 'package:get/get.dart';

import '../../../app/service/api_client.dart';
import '../../../app/service/auth_service.dart';
import '../../../app/service/notification_service.dart';
import '../../onboarding/logic/onboarding_logic.dart';
import '../state/splash_state.dart';
import '../suite/splash_pages.dart';

class SplashLogic extends GetxController {
  final SplashState state = SplashState();
  final AuthService _auth = Get.find<AuthService>();

  @override
  void onReady() {
    super.onReady();
    _decide();
  }

  Future<void> _decide() async {
    if (!_auth.isLoggedIn) return OnboardingLogic.isDone ? SplashPages.goLogin() : SplashPages.goOnboarding();
    try {
      await _auth.verify();
    } on ApiException catch (e) {
      // 401 → AuthService already logged out and moved to login.
      if (e.status == 401) return;
      // Offline / server down: keep the cached session, the home screen will show the error.
    }
    state.isChecking.value = false;
    Get.find<NotificationService>().refresh();
    SplashPages.goHome(_auth.user.value!);
  }
}
