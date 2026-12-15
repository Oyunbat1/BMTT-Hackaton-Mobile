import 'package:get/get.dart';

import '../../pages/management/suite/management_binding.dart';
import '../../pages/management/view/management_view.dart';
import '../../pages/attitude_quiz/suite/attitude_quiz_binding.dart';
import '../../pages/attitude_quiz/view/attitude_quiz_view.dart';
import '../../pages/auth/suite/auth_binding.dart';
import '../../pages/auth/view/login_view.dart';
import '../../pages/mood_check/suite/mood_check_binding.dart';
import '../../pages/onboarding/suite/onboarding_binding.dart';
import '../../pages/onboarding/view/onboarding_view.dart';
import '../../pages/mood_check/view/mood_check_view.dart';
import '../../pages/notifications/suite/notifications_binding.dart';
import '../../pages/notifications/view/notifications_view.dart';
import '../../pages/report_detail/suite/report_detail_binding.dart';
import '../../pages/report_detail/view/report_detail_view.dart';
import '../../pages/report_form/suite/report_form_binding.dart';
import '../../pages/report_form/view/report_form_view.dart';
import '../../pages/support_guide/suite/support_guide_binding.dart';
import '../../pages/support_guide/view/support_guide_view.dart';
import '../../pages/splash/suite/splash_binding.dart';
import '../../pages/staff_inbox/suite/staff_inbox_binding.dart';
import '../../pages/staff_inbox/view/staff_inbox_view.dart';
import '../../pages/staff_report/suite/staff_report_binding.dart';
import '../../pages/staff_report/view/staff_report_view.dart';
import '../../pages/splash/view/splash_view.dart';
import '../../pages/staff_home/suite/staff_home_binding.dart';
import '../../pages/staff_home/view/staff_home_view.dart';
import '../../pages/student_home/suite/student_home_binding.dart';
import '../../pages/student_home/view/student_home_view.dart';
import 'app_routes.dart';
import 'auth_middleware.dart';

abstract class AppPages {
  static const String initial = Routes.splash;

  static final List<GetPage<dynamic>> routes = <GetPage<dynamic>>[
    GetPage<dynamic>(name: Routes.splash, page: () => const SplashView(), binding: SplashBinding()),
    GetPage<dynamic>(name: Routes.login, page: () => const LoginView(), binding: AuthBinding()),
    GetPage<dynamic>(name: Routes.onboarding, page: () => const OnboardingView(), binding: OnboardingBinding()),
    GetPage<dynamic>(
      name: Routes.studentHome,
      page: () => const StudentHomeView(),
      binding: StudentHomeBinding(),
      middlewares: <GetMiddleware>[AuthMiddleware()],
    ),
    GetPage<dynamic>(
      name: Routes.complaint,
      page: () => const ReportFormView(),
      binding: ReportFormBinding(),
      middlewares: <GetMiddleware>[StudentOnlyMiddleware()],
    ),
    GetPage<dynamic>(
      name: Routes.reportPattern,
      page: () => const ReportDetailView(),
      binding: ReportDetailBinding(),
      middlewares: <GetMiddleware>[StudentOnlyMiddleware()],
    ),
    GetPage<dynamic>(
      name: Routes.supportGuide,
      page: () => const SupportGuideView(),
      binding: SupportGuideBinding(),
      middlewares: <GetMiddleware>[StudentOnlyMiddleware()],
    ),
    GetPage<dynamic>(
      name: Routes.moodCheck,
      page: () => const MoodCheckView(),
      binding: MoodCheckBinding(),
      middlewares: <GetMiddleware>[SignedInMiddleware()],
    ),
    GetPage<dynamic>(
      name: Routes.attitudeQuiz,
      page: () => const AttitudeQuizView(),
      binding: AttitudeQuizBinding(),
      middlewares: <GetMiddleware>[SignedInMiddleware()],
    ),
    GetPage<dynamic>(
      name: Routes.notifications,
      page: () => const NotificationsView(),
      binding: NotificationsBinding(),
      middlewares: <GetMiddleware>[SignedInMiddleware()],
    ),
    GetPage<dynamic>(
      name: Routes.staffInbox,
      page: () => const StaffInboxView(),
      binding: StaffInboxBinding(),
      middlewares: <GetMiddleware>[StaffOnlyMiddleware()],
    ),
    GetPage<dynamic>(
      name: Routes.staffReportPattern,
      page: () => const StaffReportView(),
      binding: StaffReportBinding(),
      middlewares: <GetMiddleware>[StaffOnlyMiddleware()],
    ),
    GetPage<dynamic>(
      name: Routes.staffHome,
      page: () => const StaffHomeView(),
      binding: StaffHomeBinding(),
      middlewares: <GetMiddleware>[AuthMiddleware()],
    ),
    GetPage<dynamic>(
      name: Routes.management,
      page: () => const ManagementView(),
      binding: ManagementBinding(),
      middlewares: <GetMiddleware>[StaffOnlyMiddleware()],
    ),
  ];
}
