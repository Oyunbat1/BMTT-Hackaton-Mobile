import 'package:get/get.dart';

import '../../../app/model/user_model.dart';
import '../../../app/service/auth_service.dart';
import '../state/student_home_state.dart';

class StudentHomeLogic extends GetxController {
  final StudentHomeState state = StudentHomeState();
  final AuthService _auth = Get.find<AuthService>();

  AppUser? get user => _auth.user.value;

  void selectTab(int index) => state.tab.value = index;
}
