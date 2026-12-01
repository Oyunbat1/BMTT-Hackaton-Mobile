import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../app/config/app_config.dart';
import '../../../app/model/user_model.dart';
import '../../../app/service/api_client.dart';
import '../../../app/service/auth_service.dart';
import '../state/auth_state.dart';

class AuthLogic extends GetxController {
  static const String _rememberKey = 'rememberedLogin';

  final AuthState state = AuthState();
  final AuthService _auth = Get.find<AuthService>();
  final GetStorage _box = GetStorage();

  /// Only the login name is remembered, never the password.
  String get rememberedLogin => _box.read<String>(_rememberKey) ?? '';

  @override
  void onInit() {
    super.onInit();
    state.rememberLogin.value = rememberedLogin.isNotEmpty;
  }

  /// Returns the user on success, null on failure (message in state.error).
  Future<AppUser?> login(String login, String password) async {
    if (login.trim().isEmpty || password.isEmpty) {
      state.error.value = 'Нэвтрэх нэр, нууц үгээ оруулна уу';
      return null;
    }
    final AppUser? user = await _signIn(login.trim(), password);
    if (user != null) {
      if (state.rememberLogin.value) {
        await _box.write(_rememberKey, login.trim());
      } else {
        await _box.remove(_rememberKey);
      }
    }
    return user;
  }

  Future<AppUser?> demoLogin(String demoAccount) => _signIn(demoAccount, AppConfig.demoPassword);

  Future<AppUser?> _signIn(String login, String password) async {
    if (state.isLoading.value) return null;
    state.isLoading.value = true;
    state.error.value = null;
    try {
      return await _auth.login(login, password);
    } on ApiException catch (e) {
      state.error.value = e.message;
      return null;
    } finally {
      state.isLoading.value = false;
    }
  }

  void togglePassword() => state.obscurePassword.toggle();

  void toggleRemember() => state.rememberLogin.toggle();
}
