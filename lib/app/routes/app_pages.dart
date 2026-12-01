import 'package:get/get.dart';

import '../../pages/auth/suite/auth_binding.dart';
import '../../pages/auth/view/login_view.dart';
import '../../pages/splash/suite/splash_binding.dart';
import '../../pages/splash/view/splash_view.dart';
import '../../pages/staff_inbox/suite/staff_inbox_binding.dart';
import '../../pages/staff_inbox/view/staff_inbox_view.dart';
import '../../pages/student_home/suite/student_home_binding.dart';
import '../../pages/student_home/view/student_home_view.dart';
import 'app_routes.dart';

abstract class AppPages {
  static const String initial = Routes.splash;

  static final List<GetPage<dynamic>> routes = <GetPage<dynamic>>[
    GetPage<dynamic>(
      name: Routes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage<dynamic>(
      name: Routes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage<dynamic>(
      name: Routes.studentHome,
      page: () => const StudentHomeView(),
      binding: StudentHomeBinding(),
    ),
    GetPage<dynamic>(
      name: Routes.staffInbox,
      page: () => const StaffInboxView(),
      binding: StaffInboxBinding(),
    ),
  ];
}
