import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'app/routes/app_pages.dart';
import 'app/service/api_client.dart';
import 'app/service/auth_service.dart';
import 'app/service/biometric_service.dart';
import 'app/service/notification_service.dart';
import 'app/service/push_service.dart';
import 'app/service/report_service.dart';
import 'app/service/sos_prefs.dart';
import 'app/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();

  Get.put<ApiClient>(ApiClient(), permanent: true);
  Get.put<AuthService>(AuthService(), permanent: true);
  await Get.putAsync<BiometricService>(() => BiometricService().init(), permanent: true);
  Get.put<ReportService>(ReportService(), permanent: true);
  Get.put<SosPrefs>(SosPrefs(), permanent: true);
  Get.put<NotificationService>(NotificationService(), permanent: true);
  // Not awaited: the app starts without waiting for Firebase.
  Get.put<PushService>(PushService(), permanent: true).init(Get.find<AuthService>().user);

  runApp(const SosApp());
}

class SosApp extends StatelessWidget {
  const SosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'HeyBro!',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      // Tap anywhere that is not a field or button to close the keyboard. It wraps the whole
      // Navigator, so every screen and dialog gets it. A tap on a field or button is handled by
      // that widget first, so typing and the send button keep the keyboard open.
      builder: (BuildContext context, Widget? child) => DarkMode.app(
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: child,
        ),
      ),
    );
  }
}
