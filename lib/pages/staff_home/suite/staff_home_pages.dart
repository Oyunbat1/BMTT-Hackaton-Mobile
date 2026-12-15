import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../staff_inbox/state/staff_inbox_state.dart';

class StaffHomePages {
  static Future<void> openInbox(InboxFilter filter) async {
    await Get.toNamed<void>(Routes.staffInbox, arguments: filter);
  }

  static void openManagement() => Get.toNamed<void>(Routes.management);

  static void openMoodCheck() => Get.toNamed<void>(Routes.moodCheck);
}
