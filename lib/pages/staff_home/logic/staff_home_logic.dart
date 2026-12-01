import 'package:get/get.dart';

import '../../../app/model/user_model.dart';
import '../../../app/service/auth_service.dart';
import '../state/staff_home_state.dart';

class StaffHomeLogic extends GetxController {
  final StaffHomeState state = StaffHomeState();
  final AuthService _auth = Get.find<AuthService>();

  AppUser? get user => _auth.user.value;

  void selectTab(int index) => state.tab.value = index;
}
