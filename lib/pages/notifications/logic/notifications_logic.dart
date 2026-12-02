import 'package:get/get.dart';

import '../../../app/model/notification_model.dart';
import '../../../app/model/user_model.dart';
import '../../../app/service/auth_service.dart';
import '../../../app/service/notification_service.dart';
import '../suite/notifications_pages.dart';

class NotificationsLogic extends GetxController {
  final NotificationService service = Get.find<NotificationService>();
  final AuthService _auth = Get.find<AuthService>();

  UserRole get role => _auth.user.value?.role ?? UserRole.student;

  @override
  void onInit() {
    super.onInit();
    service.refresh();
  }

  Future<void> reload() => service.refresh();

  void markAllRead() => service.markAllRead();

  /// Opening a notification marks it seen and goes to the report it is about.
  void open(AppNotification n) {
    service.markRead(n);
    NotificationsPages.openReport(n.reportId, isStudent: role == UserRole.student);
  }
}
