import 'package:get/get.dart';

import '../../../app/model/user_model.dart';
import '../../../app/service/api_client.dart';
import '../../../app/service/auth_service.dart';
import '../state/auth_state.dart';

class AuthLogic extends GetxController {
  final AuthState state = AuthState();
  final AuthService _auth = Get.find<AuthService>();

  /// Returns the user on success, null on failure (message in state.error).
  Future<AppUser?> login(String login, String password) async {
    if (login.trim().isEmpty || password.isEmpty) {
      state.error.value = 'Нэвтрэх нэр, нууц үгээ оруулна уу';
      return null;
    }
    state.isLoading.value = true;
    state.error.value = null;
    try {
      return await _auth.login(login.trim(), password);
    } on ApiException catch (e) {
      state.error.value = e.message;
      return null;
    } finally {
      state.isLoading.value = false;
    }
  }

  void togglePassword() => state.obscurePassword.toggle();
}
