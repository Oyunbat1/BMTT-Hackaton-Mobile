import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/widget/app_feedback.dart';
import '../../staff_inbox/state/staff_inbox_state.dart';

class StaffHomePages {
  static Future<void> openInbox(InboxFilter filter) async {
    await Get.toNamed<void>(Routes.staffInbox, arguments: filter);
  }

  static void openMoodCheck() => AppFeedback.soon('Сэтгэл санаагаа таних');
}
