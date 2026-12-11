import 'package:get/get.dart';

import '../../../app/service/api_client.dart';
import '../../../app/service/auth_service.dart';
import '../../../app/service/notification_service.dart';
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
    // Keep the splash up long enough to be seen; the session check runs meanwhile.
    final Future<void> shown = Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!_auth.isLoggedIn) {
      await shown;
      return SplashPages.goOnboarding();
    }
    try {
      await _auth.verify();
    } on ApiException catch (e) {
      // 401 → AuthService already logged out and moved to login.
      if (e.status == 401) return;
      // Offline / server down: keep the cached session, the home screen will show the error.
    }
    await shown;
    state.isChecking.value = false;
    Get.find<NotificationService>().refresh();
    SplashPages.goHome(_auth.user.value!);
  }
}
