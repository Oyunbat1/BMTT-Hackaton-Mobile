import '../model/user_model.dart';

abstract class Routes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String onboarding = '/onboarding';

  static const String studentHome = '/student';
  static const String complaint = '/student/complaint';
  static const String supportGuide = '/student/guide';
  static const String moodCheck = '/mood';
  static const String attitudeQuiz = '/quiz';

  /// Pattern for GetPage; navigate with [report].
  static const String reportPattern = '/student/report/:id';
  static String report(int id) => '/student/report/$id';
  static const String staffHome = '/staff';
  static const String notifications = '/notifications';
  static const String staffInbox = '/staff/inbox';

  /// One report for school, BEG and Ministry staff. Pattern for GetPage; navigate with [staffReport].
  static const String staffReportPattern = '/staff/report/:id';
  static String staffReport(int id) => '/staff/report/$id';
  static const String management = '/management';

  /// School, BEG and Ministry share one staff home; the server scopes what each one receives.
  /// BEG and Ministry also get the management dashboard, opened from that home.
  static String homeFor(AppUser user) => user.isStudent ? studentHome : staffHome;
}
