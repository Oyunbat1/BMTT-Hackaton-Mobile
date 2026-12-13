import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../app/config/app_config.dart';
import '../../../app/model/user_model.dart';
import '../../../app/service/api_client.dart';
import '../../../app/service/auth_service.dart';
import '../../../app/service/biometric_service.dart';
import '../../../app/widget/app_feedback.dart';
import '../state/auth_state.dart';

class AuthLogic extends GetxController {
  static const String _rememberKey = 'rememberedLogin';
  static const String biometricDeclinedKey = 'biometricDeclined';

  final AuthState state = AuthState();
  final AuthService _auth = Get.find<AuthService>();
  final GetStorage _box = GetStorage();
  final BiometricService bio = Get.find<BiometricService>();

  /// Login and password of the last successful typed sign-in, kept in memory only until the
  /// user answers the "use Face ID?" question.
  (String, String)? _typed;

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
      await _typedSignIn(login.trim(), password);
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
      _fail(e, state.error);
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
      await _typedSignIn(email.trim(), password);
    });
    return user;
  }

  /// Keeps saved biometric credentials in step with a password the user just typed.
  Future<void> _typedSignIn(String login, String password) async {
    _typed = (login, password);
    if (bio.enabled.value) await bio.save(login, password);
  }

  /// After a typed sign-in: ask once whether to use Face ID / fingerprint next time.
  bool get shouldOfferBiometric =>
      _typed != null && bio.available && !bio.enabled.value && !(_box.read<bool>(biometricDeclinedKey) ?? false);

  Future<void> answerBiometric(bool yes) async {
    final (String, String)? typed = _typed;
    _typed = null;
    if (yes && typed != null) {
      // A failed or cancelled check saves nothing; the offer comes back after the next typed sign-in.
      if (await bio.confirm()) await bio.save(typed.$1, typed.$2);
    } else {
      await _box.write(biometricDeclinedKey, true);
    }
  }

  /// Face ID / fingerprint, then sign in with the saved login. Null when cancelled or failed.
  Future<AppUser?> biometricLogin() async {
    if (state.isLoading.value || !bio.enabled.value) return null;
    final (String, String)? saved = await bio.unlock();
    if (saved == null) return null;
    state.isLoading.value = true;
    state.error.value = null;
    try {
      return await _auth.login(saved.$1, saved.$2);
    } on ApiException catch (e) {
      if (e.status == 401) {
        // The password was changed elsewhere: forget it so the button stops failing.
        await bio.clear();
        state.error.value = 'Нууц үг өөрчлөгдсөн байна. Нууц үгээрээ нэвтэрнэ үү.';
      } else {
        _fail(e, state.error);
      }
      return null;
    } finally {
      state.isLoading.value = false;
    }
  }

  Future<void> _reset(Future<void> Function() step) async {
    if (state.resetBusy.value) return;
    state.resetBusy.value = true;
    state.resetError.value = null;
    try {
      await step();
    } on ApiException catch (e) {
      _fail(e, state.resetError);
    } finally {
      state.resetBusy.value = false;
    }
  }

  /// 404 = no account for this email: a toast. Anything else shows under the form.
  void _fail(ApiException e, RxnString into) {
    if (e.status == 404) {
      into.value = null;
      AppFeedback.error(e.message);
    } else {
      into.value = e.message;
    }
  }

  void togglePassword() => state.obscurePassword.toggle();

  void toggleRemember() => state.rememberLogin.toggle();
}
