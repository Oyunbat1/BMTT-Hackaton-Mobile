import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../model/user_model.dart';
import '../service/auth_service.dart';
import 'app_routes.dart';

/// Web can open a URL like #/staff directly: send signed-out users to login,
/// and signed-in users to the home that matches their role.
class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final AppUser? user = Get.find<AuthService>().user.value;
    if (user == null) return const RouteSettings(name: Routes.login);
    final String home = Routes.homeFor(user);
    return route == home ? null : RouteSettings(name: home);
  }
}

/// Pages only a student may open (the report form): signed-out users go to login, other roles home.
class StudentOnlyMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final AppUser? user = Get.find<AuthService>().user.value;
    if (user == null) return const RouteSettings(name: Routes.login);
    return user.isStudent ? null : RouteSettings(name: Routes.homeFor(user));
  }
}

/// Pages for school, BEG and Ministry staff: signed-out users go to login, students to their home.
class StaffOnlyMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final AppUser? user = Get.find<AuthService>().user.value;
    if (user == null) return const RouteSettings(name: Routes.login);
    return user.isStudent ? RouteSettings(name: Routes.homeFor(user)) : null;
  }
}

/// Pages every signed-in user may open (notifications): signed-out users go to login.
class SignedInMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) =>
      Get.find<AuthService>().user.value == null ? const RouteSettings(name: Routes.login) : null;
}
