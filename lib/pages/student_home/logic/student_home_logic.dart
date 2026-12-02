import 'package:get/get.dart';

import '../../../app/model/user_model.dart';
import '../../../app/service/auth_service.dart';
import '../../my_reports/logic/my_reports_logic.dart';
import '../state/student_home_state.dart';

class StudentHomeLogic extends GetxController {
  final StudentHomeState state = StudentHomeState();
  final AuthService _auth = Get.find<AuthService>();

  AppUser? get user => _auth.user.value;

  void selectTab(int index) {
    // Every visit to "Миний хүсэлт" shows fresh statuses (a report may have been answered meanwhile).
    if (index == 1) Get.find<MyReportsLogic>().load();
    state.tab.value = index;
  }
}
