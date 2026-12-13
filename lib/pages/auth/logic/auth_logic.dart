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
      state.error.value = 'И-мэйл, нууц үгээ оруулна уу';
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

  void openPasswordSheet() {
    state.codeSent.value = false;
    state.resetError.value = null;
  }

  /// Step 1: email the code. The server answers the same for unknown emails.
  Future<void> requestCode(String email) => _reset(() async {
    if (!email.trim().contains('@')) throw ApiException('И-мэйл хаягаа зөв оруулна уу');
    await _auth.requestPasswordCode(email.trim());
    state.codeSent.value = true;
  });

  /// Step 2: set the new password with the code, then sign in. Returns the user on success.
  Future<AppUser?> setPassword(String email, String code, String password) async {
    AppUser? user;
    await _reset(() async {
      if (!RegExp(r'^\d{6}$').hasMatch(code.trim())) throw ApiException('И-мэйлээр ирсэн 6 оронтой кодоо оруулна уу');
      if (password.length < 8) throw ApiException('Нууц үг дор хаяж 8 тэмдэгт байна');
      await _auth.resetPassword(email.trim(), code.trim(), password);
      user = await _auth.login(email.trim(), password);
    });
    return user;
  }

  Future<void> _reset(Future<void> Function() step) async {
    if (state.resetBusy.value) return;
    state.resetBusy.value = true;
    state.resetError.value = null;
    try {
      await step();
    } on ApiException catch (e) {
      state.resetError.value = e.message;
    } finally {
      state.resetBusy.value = false;
    }
  }

  void togglePassword() => state.obscurePassword.toggle();

  void toggleRemember() => state.rememberLogin.toggle();
}
