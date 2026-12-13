import 'dart:typed_data';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/model/user_model.dart';
import '../../../app/service/api_client.dart';
import '../../../app/service/auth_service.dart';
import '../../../app/service/biometric_service.dart';
import '../../../app/widget/app_feedback.dart';
import '../../auth/logic/auth_logic.dart';
import '../state/settings_state.dart';
import '../view/biometric_sheets.dart';

class SettingsLogic extends GetxController {
  final SettingsState state = SettingsState();
  final AuthService _auth = Get.find<AuthService>();
  final ApiClient _api = Get.find<ApiClient>();

  final BiometricService bio = Get.find<BiometricService>();

  AppUser? get user => _auth.user.value;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  void search(String text) => state.query.value = text.trim().toLowerCase();

  Future<void> logout() => _auth.logout();

  /// Email, school, class, education office and photo time for "Миний бүртгэл"; stays null when offline.
  Future<void> loadProfile() async {
    state.profileLoading.value = true;
    try {
      final Map<String, dynamic> data = await _api.get('/me');
      final Map<String, dynamic>? p = data['profile'] as Map<String, dynamic>?;
      state.profile.value = p;
      state.avatarAt.value = (p?['avatarAt'] as num?)?.toInt();
    } on ApiException {
      // Offline: the sheet shows dashes and the avatar falls back to initials.
    } finally {
      state.profileLoading.value = false;
    }
  }

  /// Students only. The picker already shrinks the photo to 512 px, so uploads stay small.
  Future<void> pickAvatar(ImageSource source) async {
    final XFile? file;
    try {
      file = await ImagePicker().pickImage(source: source, maxWidth: 512, maxHeight: 512, imageQuality: 82);
    } catch (_) {
      AppFeedback.error('Зураг нээж чадсангүй. Тохиргоонд камер, зургийн сангийн зөвшөөрлөө шалгана уу.');
      return;
    }
    if (file == null) return; // cancelled
    final Uint8List bytes = await file.readAsBytes();
    final String type = bytes.isNotEmpty && bytes[0] == 0x89 ? 'image/png' : 'image/jpeg';
    state.avatarBusy.value = true;
    try {
      final Map<String, dynamic> res = await _api.postBytes('/me/avatar', bytes, type);
      state.avatarAt.value = (res['avatarAt'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch;
      AppFeedback.success('Профайл зураг шинэчлэгдлээ');
    } on ApiException catch (e) {
      AppFeedback.error(e.message);
    } finally {
      state.avatarBusy.value = false;
    }
  }

  Future<void> removeAvatar() async {
    state.avatarBusy.value = true;
    try {
      await _api.delete('/me/avatar');
      state.avatarAt.value = null;
      AppFeedback.success('Профайл зураг устгагдлаа');
    } on ApiException catch (e) {
      AppFeedback.error(e.message);
    } finally {
      state.avatarBusy.value = false;
    }
  }

  /// On: asks for the password here (it is what the phone stores) and checks it with Face ID.
  /// Off: confirms, then forgets the saved login.
  Future<void> toggleBiometric() async {
    if (bio.enabled.value) {
      final bool? off = await Get.bottomSheet<bool>(BiometricOffSheet(label: bio.label), isScrollControlled: true);
      if (off != true) return;
      await bio.clear();
      AppFeedback.success('${bio.label} унтарлаа', 'Дараа нь и-мэйл, нууц үгээрээ нэвтэрнэ.');
    } else {
      final bool? on = await Get.bottomSheet<bool>(
        BiometricOnSheet(label: bio.label, onSubmit: enableBiometric),
        isScrollControlled: true,
      );
      if (on == true) AppFeedback.success('${bio.label} асаалттай', 'Дараагийн удаа нэг товшилтоор нэвтэрнэ.');
    }
  }

  /// Checks [password] against the server, then Face ID, then saves both. Returns an error to show, or null.
  Future<String?> enableBiometric(String password) async {
    if (password.isEmpty) return 'Нууц үгээ оруулна уу';
    if (state.profile.value == null) await loadProfile();
    final String? login = state.profile.value?['login'] as String?;
    if (login == null) return 'Сервертэй холбогдож чадсангүй. Интернэтээ шалгана уу.';
    try {
      await _auth.login(login, password);
    } on ApiException catch (e) {
      return e.status == 401 ? 'Нууц үг буруу байна' : e.message;
    }
    if (!await bio.confirm()) return '${bio.label} баталгаажсангүй. Дахин оролдоно уу.';
    await bio.save(login, password);
    await GetStorage().remove(AuthLogic.biometricDeclinedKey);
    return null;
  }
}
