import '../model/user_model.dart';

abstract class Routes {
  static const String splash = '/splash';
  static const String login = '/login';

  static const String studentHome = '/student';
  static const String staffInbox = '/inbox';

  /// Student → SOS home, everyone else → inbox.
  static String homeFor(AppUser user) => user.isStudent ? studentHome : staffInbox;
}
