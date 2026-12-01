import 'package:get/get.dart';

import '../../../app/model/user_model.dart';
import '../../../app/service/auth_service.dart';
import '../state/settings_state.dart';

class SettingsLogic extends GetxController {
  final SettingsState state = SettingsState();
  final AuthService _auth = Get.find<AuthService>();

  AppUser? get user => _auth.user.value;

  void search(String text) => state.query.value = text.trim().toLowerCase();

  Future<void> logout() => _auth.logout();
}
