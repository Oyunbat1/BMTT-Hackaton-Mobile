import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/widget/app_feedback.dart';
import '../../staff_inbox/state/staff_inbox_state.dart';

class StaffHomePages {
  static void openTasks() => Get.toNamed<void>(Routes.staffInbox, arguments: InboxFilter.active);

  /// The backend has no separate "help" type yet, so every report is a complaint for now.
  static void openComplaints() => Get.toNamed<void>(Routes.staffInbox, arguments: InboxFilter.all);

  // TODO: needs a help-request type in the backend (BA decision).
  static void openHelpRequests() => AppFeedback.soon('Тусламжийн хүсэлтүүд');

  static void openNotifications() => AppFeedback.soon('Мэдэгдэл');
}
